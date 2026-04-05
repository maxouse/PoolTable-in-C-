#ifndef CUE_H
#define CUE_H

#include <QObject>
#include "ball.h"

class Cue : public QObject
{
    Q_OBJECT
    // Propriétés pour que le QML puisse dessiner la queue de billard
    Q_PROPERTY(double angle READ getAngle WRITE setAngle NOTIFY angleChanged)
    Q_PROPERTY(double power READ getPower WRITE setPower NOTIFY powerChanged)
    Q_PROPERTY(bool isActive READ getIsActive NOTIFY isActiveChanged)

private:
    double angle;    // En degrés ou radians (pour l'affichage)
    double power;    // La force du coup (longueur du recul visuel)
    bool isActive;   // Est-ce qu'on est en train de viser ?

public:
    explicit Cue(QObject *parent = nullptr);

    // Getters
    double getAngle() const { return angle; }
    double getPower() const { return power; }
    bool getIsActive() const { return isActive; }

    // Setters (Le QML pourra modifier l'angle quand tu bouges la souris)
    void setAngle(double angle);
    void setPower(double power);
    void setIsActive(bool active);

    // Action
    void strike(Ball &ball);

signals:
    void angleChanged();
    void powerChanged();
    void isActiveChanged();
};

#endif // CUE_H
