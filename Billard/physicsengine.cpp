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
    VectorN diff = b1.getPosition() - b2.getPosition();
    double dist = diff.getNorm();
    double minDist = b1.getRadius() + b2.getRadius();
    return (dist < minDist);
}

bool PhysicsEngine::resolveCollision(Ball &b1, Ball &b2) {
    VectorN diff = b2.getPosition() - b1.getPosition();
    double dist = diff.getNorm();
    if (dist == 0) return false;
    VectorN normal = diff * (1.0 / dist);

    // RESOLUTION STATIQUE
    double overlap = (b1.getRadius() + b2.getRadius()) - dist;
    b1.setPosition(b1.getPosition() - normal * (overlap / 2.0));
    b2.setPosition(b2.getPosition() + normal * (overlap / 2.0));

    // RESOLUTION DYNAMIQUE
    VectorN relVel = b1.getVelocity() - b2.getVelocity();
    double dotProduct = relVel[0] * normal[0] + relVel[1] * normal[1];

    if (dotProduct > 0) {
        VectorN impulse = normal * dotProduct;
        b1.setVelocity(b1.getVelocity() - impulse);
        b2.setVelocity(b2.getVelocity() + impulse);

        return true; // Il y a eu un vrai choc physique !
    }
    return false; // Pas de vrai choc dynamique
}

bool PhysicsEngine::resolveWallCollision(Ball &ball, const Table &table){
    VectorN pos = ball.getPosition();
    VectorN vel = ball.getVelocity();
    double r = ball.getRadius();

    double W = table.getWidth();
    double H = table.getHeight();
    double margin = 15.0;

    double x = pos[0];
    double y = pos[1];
    double vx = vel[0];
    double vy = vel[1];

    bool hasBounced = false; // On crée un marqueur

    // --- TEST HORIZONTAL ---
    if (x - r < margin) {
        x = margin + r;
        vx = -vx;
        hasBounced = true;
    }
    else if (x + r > W - margin) {
        x = W - margin - r;
        vx = -vx;
        hasBounced = true;
    }

    // --- TEST VERTICAL ---
    if (y - r < margin) {
        y = margin + r;
        vy = -vy;
        hasBounced = true;
    }
    else if (y + r > H - margin) {
        y = H - margin - r;
        vy = -vy;
        hasBounced = true;
    }

    if (hasBounced) {
        VectorN newPos(2);
        VectorN newVel(2);
        newPos[0] = x;
        newPos[1] = y;
        newVel[0] = vx;
        newVel[1] = vy;
        ball.setPosition(newPos);
        ball.setVelocity(newVel);
    }

    return hasBounced; // On renvoie l'information au GameManager
}
