#include "table.h"

Table::Table(QObject *parent) :
    QObject(parent),
    width(700),
    height(350),
    friction(0.4),
    bordureWidth(15),
    pockets(6){
    pockets.push_back(VectorN(2)); pockets[0][0] = bordureWidth;           pockets[0][1] = bordureWidth;          // HAUT GAUCHE
    pockets.push_back(VectorN(2)); pockets[1][0] = width / 2.0; pockets[1][1] = bordureWidth;          // HAUT MILIEU
    pockets.push_back(VectorN(2)); pockets[2][0] = width - bordureWidth;   pockets[2][1] = bordureWidth;          // HAUT DROITE

    pockets.push_back(VectorN(2)); pockets[3][0] = bordureWidth;           pockets[3][1] = height - bordureWidth; // BAS GAUCHE
    pockets.push_back(VectorN(2)); pockets[4][0] = width / 2.0; pockets[4][1] = height - bordureWidth; // BAS MILIEU
    pockets.push_back(VectorN(2)); pockets[5][0] = width - bordureWidth;   pockets[5][1] = height - bordureWidth; // BAS DROITE
}
void Table::checkPockets(Ball &ball){
    double pocketRadius = 25.0;
    for (int i = 0; i < pockets.size(); i++) {
        VectorN diff = pockets[i] - ball.getPosition();
        double dist = diff.getNorm();

        if (dist < 0.8*pocketRadius) {
            ball.setIsSunk(true);

            VectorN zero(2);
            ball.setVelocity(zero);

            return;
        }

    }

}
