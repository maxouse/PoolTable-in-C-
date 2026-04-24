    #include "ball.h"
    #include <cmath>
    using namespace std;

    int Ball::compteur = 0;

    Ball::Ball(QObject *parent)
        : QObject(parent),     // 1. Initialise la base Qt
        id(++compteur),
        r(12.0),             // Rayon par défaut (en pixels)
        mass(1.0),
        isSunk(false),
        velocity(2),
        position(2)
    {
        // par défaut position/vitesse nulle
        position[0] = 0.0;
        position[1] = 0.0;

        velocity[0] = 0.0;
        velocity[1] = 0.0;
    }

    void Ball::setVelocity(const VectorN& V) {
        // Si la taille ne correspond pas, on rejette la modification violemment
        if (V.getTaille() != velocity.getTaille()) {
            throw std::invalid_argument("Erreur Ball : La vélocité assignée doit être un vecteur de dimension 2.");
        }
        velocity = V;
    }

    void Ball::setPosition(const VectorN& P) {
        if (P.getTaille() != position.getTaille()) {
            throw std::invalid_argument("Erreur Ball : La position assignée doit être un vecteur de dimension 2.");
        }
        position = P;
    }

    bool Ball::isMotionless() {
        double epsilon = 6;
        return velocity.getNorm() < epsilon;
    }

    void Ball::update(double dt){
        if (isSunk){
            return;
            }
        else {
            position = position + velocity * dt;
            emit positionChanged();
            }
    }

    void Ball::setIsSunk(bool s) {
        if (isSunk != s) { // On vérifie si la valeur change vraiment
            isSunk = s;    // On met à jour la variable privée
            emit sunkChanged(); // On prévient l'affichage
        }
    }

    void Ball::setColor(QString c) {
        color = c;
    }
