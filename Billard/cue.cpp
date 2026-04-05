#include "cue.h"
#include <cmath>

Cue::Cue(QObject *parent)
    : QObject(parent),     // 1. Initialise la base Qt
    angle(0),
    power(0),             // Rayon par défaut (en pixels)
    isActive(false) {}

void Cue::setAngle(double a){
    angle = a;
    emit angleChanged();
}
void Cue::setPower(double p){
    power = p ;
    emit powerChanged();
}
void Cue::strike(Ball &ball){
    double vx = power*cos(angle);
    double vy = power*sin(angle);
    VectorN nouvelleVitesse(2);

    nouvelleVitesse[0]=vx;
    nouvelleVitesse[1]=vy;

    ball.setVelocity(nouvelleVitesse);

    setIsActive(false);

}

void Cue::setIsActive(bool active){
    isActive=active;
    emit isActiveChanged();
}

