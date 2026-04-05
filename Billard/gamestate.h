#ifndef GAMESTATE_H
#define GAMESTATE_H

#include <QObject>

class GameStatus : public QObject
{
    Q_OBJECT
public:

    enum State {
        WaitPlayer,
        BallsMoving,
        GameOver,
        FoulPlacement
    };
    Q_ENUM(State) // Cette macro magique rend l'enum lisible par le QML
};

typedef GameStatus::State GameState;

#endif // GAMESTATE_H
