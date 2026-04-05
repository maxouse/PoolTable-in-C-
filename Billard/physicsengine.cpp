#include "physicsengine.h"
#include "table.h"

PhysicsEngine::PhysicsEngine() {}

void PhysicsEngine :: applyFriction(Ball &ball, double dt, const Table &table){
    double f = table.getFriction();
    VectorN currentV = ball.getVelocity();
    VectorN newV = currentV * (1-f*dt);     // on update la vitesse
    ball.setVelocity(newV);

    if (ball.isMotionless()) {
        VectorN stop(2);
        ball.setVelocity(stop);}
}

bool PhysicsEngine::checkCollision(const Ball &b1, const Ball &b2) {
    // On calcule la distance entre les deux centres
    VectorN diff = b1.getPosition() - b2.getPosition();
    double dist = diff.getNorm();

    double minDist = b1.getRadius() + b2.getRadius();

    // Si la distance est inférieure à la somme des rayons, il y a choc
    return (dist < minDist);
}
void PhysicsEngine::resolveCollision(Ball &b1, Ball &b2) {

    VectorN diff = b2.getPosition() - b1.getPosition();
    double dist = diff.getNorm();
    if (dist == 0) return; // Sécurité si les billes sont exactement au même endroit
    VectorN normal = diff * (1.0 / dist); // Vecteur unitaire de collision



    // RESOLUTION STATIQUE (On empêche les billes de fusionner)
    double overlap = (b1.getRadius() + b2.getRadius()) - dist;
    b1.setPosition(b1.getPosition() - normal * (overlap / 2.0));
    b2.setPosition(b2.getPosition() + normal * (overlap / 2.0));



    // RESOLUTION DYNAMIQUE (Le rebond)
    // vitesse relative
    VectorN relVel = b1.getVelocity() - b2.getVelocity();

    // (Produit scalaire : x1*x2 + y1*y2)
    double dotProduct = relVel[0] * normal[0] + relVel[1] * normal[1];

    // On ne traite le choc que si elles se rapprochent (dotProduct > 0)
    if (dotProduct > 0) {
        // Pour des billes de même masse
        VectorN impulse = normal * dotProduct;

        b1.setVelocity(b1.getVelocity() - impulse);
        b2.setVelocity(b2.getVelocity() + impulse);
    }
}
void PhysicsEngine::resolveWallCollision(Ball &ball, const Table &table){
    VectorN pos = ball.getPosition();
    VectorN vel = ball.getVelocity();
    double r = ball.getRadius();

    double W = table.getWidth();
    double H = table.getHeight();

    // La largeur de la bordure en bois (doit correspondre au QML)
    double margin = 15.0;

    double x = pos[0];
    double y = pos[1];
    double vx = vel[0];
    double vy = vel[1];

    // --- TEST HORIZONTAL (Murs Gauche et Droit) ---
    if (x - r < margin) {              // Rebond sur la bande gauche
        x = margin + r;                // On replace la bille contre la bande
        vx = -vx;
    }
    else if (x + r > W - margin) {     // Rebond sur la bande droite
        x = W - margin - r;
        vx = -vx;
    }

    // --- TEST VERTICAL (Murs Haut et Bas) ---
    if (y - r < margin) {              // Rebond sur la bande haute
        y = margin + r;
        vy = -vy;
    }
    else if (y + r > H - margin) {     // Rebond sur la bande basse
        y = H - margin - r;
        vy = -vy;
    }

    VectorN newPos(2);
    VectorN newVel(2);

    newPos[0] = x;
    newPos[1] = y;
    newVel[0] = vx;
    newVel[1] = vy;

    ball.setPosition(newPos);
    ball.setVelocity(newVel); // (Avec la correction de la vitesse appliquée précédemment !)
    return;
}
