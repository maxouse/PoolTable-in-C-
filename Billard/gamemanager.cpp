#include "gamemanager.h"
#include "QTimer"
#include <qdebug.h>

// Le constructeur doit accepter le pointeur 'parent' et le donner à QObject
GameManager::GameManager(QObject *parent) : QObject(parent)
{
    isFoul = false;
    score = 0;
    double radius = 10.0;
    double diameter = radius * 2.0;
    state = GameState :: WaitPlayer;
    emit stateChanged();

    // Création de la bille blanche et du vecteur d'ensemble des billes allBalls
    Ball* whiteBall = new Ball(this); // this ici indique que la balle appartient à la classe
    VectorN whitePos(2);
    whitePos[0] = poolTable.getWidth() * 0.25;
    whitePos[1] = poolTable.getHeight() * 0.5;
    whiteBall->setPosition(whitePos);
    // --- LA BILLE BLANCHE ---
    whiteBall->setIsWhite(true);
    whiteBall->setColor("#ffffff");
    whiteBall->setNumber(0);
    allBalls.push_back(whiteBall);

    // Ordre de placement officiel pour un beau triangle
    // L'index 4 (le 5ème chiffre) est bien le 8 !
    int placement[15] = {
        1,          // Ligne 1 (Apex)
        9, 2,       // Ligne 2
        10, 8, 3,   // Ligne 3 (La 8 est au centre !)
        11, 7, 14, 4, // Ligne 4
        5, 13, 15, 6, 12 // Ligne 5 (Coins : un plein (5), un rayé (12))
    };

    double startX = poolTable.getWidth() * 0.7;
    double startY = poolTable.getHeight() * 0.5;
    int index = 0;

    for (int row = 0; row < 5; ++row) {
        for (int col = 0; col <= row; ++col) {
            Ball* b = new Ball(this);
            VectorN pos(2);
            pos[0] = startX + (row * (diameter + 0.1));
            pos[1] = startY - (row * radius) + (col * (diameter + 0.1));
            b->setPosition(pos);
            b->setIsWhite(false);

            // 1. On donne le numéro en fonction du placement
            int num = placement[index];
            b->setNumber(num);

            // 2. On déduit la couleur automatiquement grâce au numéro
            if (num == 1 || num == 9)       b->setColor("#f1c40f"); // Jaune
            else if (num == 2 || num == 10) b->setColor("#2980b9"); // Bleu
            else if (num == 3 || num == 11) b->setColor("#e74c3c"); // Rouge
            else if (num == 4 || num == 12) b->setColor("#8e44ad"); // Violet
            else if (num == 5 || num == 13) b->setColor("#e67e22"); // Orange
            else if (num == 6 || num == 14) b->setColor("#27ae60"); // Vert
            else if (num == 7 || num == 15) b->setColor("#800000"); // Bordeaux
            else if (num == 8)              b->setColor("#111111"); // Noir

            index++;
            allBalls.push_back(b);
        }
    }

    QTimer *timer = new QTimer(this);
    connect(timer, &QTimer::timeout, this, &GameManager::update);
    timer->start(16); // Lance la boucle à ~60 FPS
}

GameManager::~GameManager() {
    // On nettoie la mémoire en supprimant toutes les billes créées avec 'new'
    for (Ball* b : allBalls) {
        delete b;
    }
}

QVariantList GameManager::getAllBalls() const  {
    QVariantList list;
    for (Ball* b : allBalls) {
        list.append(QVariant::fromValue(b));
    }
    return list;
}

void GameManager::update() {
    double dt = 0.016;

    for (Ball *b : allBalls) {
        if (!b->isMotionless()) {
            qDebug() << "Bille en mouvement ! Vitesse :" << b->getVelocity().getNorm();
        }
    }

    // Gestions des collisions entre balles
    for (int i = 0; i < allBalls.size(); ++i) {
        for (int j = i + 1; j < allBalls.size(); ++j) {
            if (!allBalls[i]->getIsSunk() && !allBalls[j]->getIsSunk()) { // empeche les collisions avec balles sunk
                if (physics.checkCollision(*allBalls[i], *allBalls[j])) {
                    physics.resolveCollision(*allBalls[i], *allBalls[j]);
                }
            }
        }
    }

    // MAJ individuelle : frottements, collisions avec murs, balles dans trous
    // MAJ individuelle : frottements, collisions avec murs, balles dans trous
    for (Ball *b : allBalls) {
        if (!b->getIsSunk()) {
            physics.applyFriction(*b, dt, poolTable);
            physics.resolveWallCollision(*b, poolTable);

            // On mémorise l'état AVANT de vérifier les trous
            bool wasSunk = b->getIsSunk();

            poolTable.checkPockets(*b);

            // si elle tombe à cet instant précis :
            if (!wasSunk && b->getIsSunk()) {
                if (b == allBalls[0]) {
                    // bille blanche -> fausse
                    score -= 1000;
                    isFoul = true;
                } else {
                    // C'est une bille normale
                    score += 500;
                }
                emit scoreChanged(); // On met à jour l'affichage
            }

            // On ne déplace la bille que si elle est encore sur la table
            if (!b->getIsSunk()) {
                b->update(dt);
            }
        }
    }

    // Changement d'état du jeu (à la fin de update)
    if (state == GameState::BallsMoving && allBallsStopped()) {
        if (allBallsSunk()) {
            state = GameState::GameOver;
            emit stateChanged();
        }
        else if (isFoul) {
            // Si une faute a été commise, on passe en mode replacement
            state = GameState::FoulPlacement;
            emit stateChanged();
            isFoul = false; // On réinitialise pour le prochain tour
        }
        else {
            state = GameState::WaitPlayer;
            emit stateChanged();
        }
    }
}


void GameManager::placeWhiteBall(double x, double y) {
    if (state == GameState::FoulPlacement) {
        VectorN pos(2);
        pos[0] = x;
        pos[1] = y;

        // On téléporte la blanche et on la ressuscite
        allBalls[0]->setPosition(pos);
        allBalls[0]->setIsSunk(false); // Appelle setSunk ou setIsSunk selon ton code

        // On repasse en mode normal (la queue réapparaît)
        state = GameState::WaitPlayer;
        emit stateChanged();
    }
}

// vérifie si toutes les balles sont arretées
bool GameManager::allBallsStopped() const{
    for (Ball *b : allBalls){
        if (!b->getIsSunk() && !b->isMotionless())//!b->getIsSunk  permet de ne pas faire de calcul de distance couteux si la balle est sunk
            {
            return false;
        }
    }
    return true;
}

// si le joueur a réussi à mettre toutes les billes dans les trous
bool GameManager :: allBallsSunk() const{
    for (int i = 1; i< allBalls.size(); i++ ){
        if (!allBalls[i]->getIsSunk())
        {
            return false;
        }
    }
    return true;

}

void GameManager :: shoot(double power, double angle){
    // On vérifie qu'on a le droit de tirer
    if (state == GameState::WaitPlayer) {

        // 1. On configure la queue de billard
        myCue.setPower(power);
        myCue.setAngle(angle);

        // 2. La queue frappe la bille blanche (qui est à l'index 0)
        // L'étoile (*) transforme le pointeur Ball* en référence Ball&
        myCue.strike(*allBalls[0]);

        // 3. On change l'état du jeu
        state = GameState::BallsMoving;
        emit stateChanged(); // Très important pour que la queue disparaisse à l'écran !
    }
}
