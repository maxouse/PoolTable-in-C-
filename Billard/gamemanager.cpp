#include "gamemanager.h"
#include "QTimer"
#include <qdebug.h>
#include "vectorn.h"

GameManager::GameManager(QObject *parent) : QObject(parent)
{
    isFoul = false;
    score = 0;
    double radius = 10.0;
    double diameter = radius * 2.0;
    state = GameState :: WaitPlayer;
    emit stateChanged();

    Ball* whiteBall = new Ball(this);
    VectorN whitePos(2);
    whitePos[0] = poolTable.getWidth() * 0.25;
    whitePos[1] = poolTable.getHeight() * 0.5;
    whiteBall->setPosition(whitePos);
    whiteBall->setIsWhite(true);
    whiteBall->setColor("#ffffff");
    whiteBall->setNumber(0);
    allBalls.push_back(whiteBall);

    int placement[15] = {
        1, 9, 2, 10, 8, 3, 11, 7, 14, 4, 5, 13, 15, 6, 12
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

            int num = placement[index];
            b->setNumber(num);

            if (num == 1 || num == 9)       b->setColor("#f1c40f");
            else if (num == 2 || num == 10) b->setColor("#2980b9");
            else if (num == 3 || num == 11) b->setColor("#e74c3c");
            else if (num == 4 || num == 12) b->setColor("#8e44ad");
            else if (num == 5 || num == 13) b->setColor("#e67e22");
            else if (num == 6 || num == 14) b->setColor("#27ae60");
            else if (num == 7 || num == 15) b->setColor("#800000");
            else if (num == 8)              b->setColor("#111111");

            index++;
            allBalls.push_back(b);
        }
    }

    QTimer *timer = new QTimer(this);
    connect(timer, &QTimer::timeout, this, &GameManager::update);
    timer->start(16);
}

GameManager::~GameManager() {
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
    if (isPaused) return; // Si le jeu est en pause, on bloque les calculs physiques !
    double dt = 0.016;

    // --- SON : Collisions entre balles ---
    for (int i = 0; i < allBalls.size(); ++i) {
        for (int j = i + 1; j < allBalls.size(); ++j) {
            if (!allBalls[i]->getIsSunk() && !allBalls[j]->getIsSunk()) {
                if (physics.checkCollision(*allBalls[i], *allBalls[j])) {
                    // Si resolveCollision renvoie true, on joue le son !
                    if (physics.resolveCollision(*allBalls[i], *allBalls[j])) {
                        emit playBallCollisionSound();
                    }
                }
            }
        }
    }

    for (Ball *b : allBalls) {
        if (!b->getIsSunk()) {
            physics.applyFriction(*b, dt, poolTable);

            // --- SON : Collisions avec les bandes ---
            // Si resolveWallCollision renvoie true, on joue le son !
            if (physics.resolveWallCollision(*b, poolTable)) {
                emit playRailCollisionSound();
            }

            bool wasSunk = b->getIsSunk();
            poolTable.checkPockets(*b);

            // --- GESTION DES TROUS ---
            if (!wasSunk && b->getIsSunk()) {
                bool isActualFoul = false;
                int pointsGained = 0;

                if (b == allBalls[0]) {
                    pointsGained = -1000;
                    score += pointsGained;
                    isFoul = true;
                    isActualFoul = true;
                } else if (b->getNumber() == 8) {
                    int remainingBalls = 0;
                    for (int i = 1; i < allBalls.size(); i++) {
                        if (!allBalls[i]->getIsSunk() && allBalls[i]->getNumber() != 8) remainingBalls++;
                    }

                    if (remainingBalls > 0) {
                        state = GameState::GameOver;
                        isActualFoul = true; // On perd, donc son de faute
                        emit stateChanged();
                        emit gameOverEvent(false, "Défaite : La bille noire (8) a été rentrée trop tôt !");
                    } else {
                        pointsGained = 5000;
                        score += pointsGained;
                        state = GameState::GameOver;
                        emit stateChanged();
                        emit gameOverEvent(true, "Victoire : Vous avez rentré la bille 8 en dernier !");
                    }
                } else {
                    pointsGained = 500;
                    score += pointsGained;
                }

                // On envoie le signal avec : (Est-ce une faute ?, Position X, Position Y)
                emit playPocketSound(isActualFoul, b->getPosition()[0], b->getPosition()[1]);
                emit scoreChanged();
            }

            if (!b->getIsSunk()) {
                b->update(dt);
            }
        }
    }

    if (state == GameState::BallsMoving && allBallsStopped()) {
        if (allBallsSunk()) {
            state = GameState::GameOver;
            emit stateChanged();
            emit gameOverEvent(true, "Table nettoyée ! Vous avez gagné.");
        }
        else if (isFoul) {
            state = GameState::FoulPlacement;
            emit stateChanged();
            isFoul = false;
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

        allBalls[0]->setPosition(pos);
        allBalls[0]->setIsSunk(false);

        state = GameState::WaitPlayer;
        emit stateChanged();
    }
}

bool GameManager::allBallsStopped() const{
    for (Ball *b : allBalls){
        if (!b->getIsSunk() && !b->isMotionless()) {
            return false;
        }
    }
    return true;
}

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
    if (state == GameState::WaitPlayer) {
        myCue.setPower(power);
        myCue.setAngle(angle);
        myCue.strike(*allBalls[0]);

        // --- SON : Tir de la queue ---
        emit playShootSound();

        state = GameState::BallsMoving;
        emit stateChanged();
    }
}

void GameManager::setPaused(bool p) {
    isPaused = p;
}

void GameManager::startGame(int mode) {
    try {
        if (allBalls.empty()) {
            throw std::runtime_error("Erreur critique : Aucune bille n'a été initialisée !");
        }

        currentMode = mode;
        resetGame();

    } catch (const std::exception& e) {
        qDebug() << "Exception attrapée :" << e.what();
    }
}

void GameManager::resetGame() {
    score = 0;
    isFoul = false;
    state = GameState::WaitPlayer;
    isPaused = false;

    VectorN zero(2);

    // 1. Replacer la blanche
    VectorN whitePos(2); // On crée un vecteur de 2 dimensions
    whitePos[0] = poolTable.getWidth() * 0.25; // On met le X dans la première case
    whitePos[1] = poolTable.getHeight() * 0.5; // On met le Y dans la deuxième case
    allBalls[0]->setPosition(whitePos);        // On donne ce vecteur à la bille

    allBalls[0]->setVelocity(zero);
    allBalls[0]->setIsSunk(false);

    double startX = poolTable.getWidth() * 0.7;
    double startY = poolTable.getHeight() * 0.5;
    double radius = 10.0;
    double diameter = radius * 2.0;

    if (currentMode == 15) {
        // Mode Classique : On reforme le triangle
        int index = 1;
        for (int row = 0; row < 5; ++row) {
            for (int col = 0; col <= row; ++col) {
                Ball* b = allBalls[index];
                VectorN pos(2);
                pos[0] = startX + (row * (diameter + 0.1));
                pos[1] = startY - (row * radius) + (col * (diameter + 0.1));

                b->setPosition(pos);
                b->setVelocity(zero);
                b->setIsSunk(false);
                index++;
            }
        }
    } else if (currentMode == 3) {
        // Mode Entraînement : On cache toutes les billes dans les trous par défaut
        for(int i = 1; i <= 15; i++) {
            allBalls[i]->setVelocity(zero);
            allBalls[i]->setIsSunk(true);
        }

        // Puis on replace uniquement 3 billes sur la table en utilisant VectorN correctement

        // La bille jaune (1)
        VectorN pos1(2);
        pos1[0] = startX;
        pos1[1] = startY;
        allBalls[1]->setPosition(pos1);
        allBalls[1]->setIsSunk(false);

        // La bille bleue (qui est à l'index 3 dans ton tableau placement)
        VectorN pos2(2);
        pos2[0] = startX + diameter;
        pos2[1] = startY - radius;
        allBalls[3]->setPosition(pos2);
        allBalls[3]->setIsSunk(false);

        // La bille noire (8) (qui est à l'index 5 dans ton tableau placement)
        VectorN pos8(2);
        pos8[0] = startX + diameter;
        pos8[1] = startY + radius;
        allBalls[5]->setPosition(pos8);
        allBalls[5]->setIsSunk(false);
    }

    emit scoreChanged();
    emit stateChanged();
}
