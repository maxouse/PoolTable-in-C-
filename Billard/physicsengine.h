#ifndef PHYSICSENGINE_H
#define PHYSICSENGINE_H

#include "ball.h"
#include "table.h"

class PhysicsEngine
{
public:
    PhysicsEngine();
    void applyFriction(Ball &ball, double dt,const Table &table);
    bool checkCollision(const Ball &Ball1, const Ball &Ball2);
    void resolveCollision(Ball &Ball1, Ball &Ball2);
    void resolveWallCollision(Ball &Ball, const Table &Table);

};

#endif // PHYSICSENGINE_H
