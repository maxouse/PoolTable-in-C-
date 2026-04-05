#ifndef TABLE_H
#define TABLE_H

#include <QObject>
#include <vector>
#include "vectorn.h"
#include "ball.h" // Nécessaire pour checkPockets(const Ball &ball)

class Table : public QObject
{
    Q_OBJECT
    // Propriétés pour que le QML sache quelle taille dessiner
    Q_PROPERTY(double width READ getWidth CONSTANT)
    Q_PROPERTY(double height READ getHeight CONSTANT)

private:
    int width;
    int height;
    double friction;
    int bordureWidth;
    std::vector<VectorN> pockets;

public:
    explicit Table(QObject *parent = nullptr);

    // gets
    int getWidth() const { return width; }
    int getHeight() const { return height; }
    int getBordureWidth() const {return bordureWidth;}

    void checkPockets( Ball &ball);
    double getFriction() const { return friction; }
};

#endif // TABLE_H
