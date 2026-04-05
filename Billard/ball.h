#ifndef BALL_H
#define BALL_H

#include <QObject> // Indispensable
#include "vectorn.h"

class Ball : public QObject // Doit hériter de QObject
{
    Q_OBJECT

    Q_PROPERTY(double x READ getX NOTIFY positionChanged)
    Q_PROPERTY(double y READ getY NOTIFY positionChanged)
    Q_PROPERTY(bool isSunk READ getIsSunk NOTIFY sunkChanged)
    Q_PROPERTY(bool isWhite READ getIsWhite CONSTANT)
    Q_PROPERTY(double radius READ getRadius CONSTANT)


private:
    static int compteur;
    int id;
    double r;
    double mass;
    bool isSunk;
    VectorN velocity;
    VectorN position;
    bool isWhite;

public:
    explicit Ball(QObject *parent = nullptr);
    void update(double dt);
    bool isMotionless();

    //gets
    VectorN getPosition() const {return position; }
    double getX() {return position[0];}
    double getY() {return position[1];}
    VectorN getVelocity() const {return velocity; }
    bool getIsSunk() const { return isSunk; }
    double getRadius()const { return r;}
    bool getIsWhite() const {return isWhite;}

    //sets
    void setIsSunk(bool b);
    void setVelocity(const VectorN &V);
    void setPosition(const VectorN &P);
    void setIsWhite(bool b) {isWhite = b; return;}


signals:
    void positionChanged();
    void sunkChanged();
};

#endif
