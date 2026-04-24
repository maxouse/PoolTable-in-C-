#ifndef GAMEMANAGER_H
#define GAMEMANAGER_H

#include <QObject>
#include <vector>
#include <QVariantList> // <--- AJOUTER ÇA
#include <QVariant>     // <--- AJOUTER ÇA
#include "ball.h"
#include "table.h"
#include "physicsengine.h"
#include "gamestate.h"
#include "cue.h"

class GameManager : public QObject
{
    Q_OBJECT

    // Déclaration des propriétés pour le QML
    Q_PROPERTY(int score READ getScore NOTIFY scoreChanged)
    Q_PROPERTY(QVariantList allBalls READ getAllBalls NOTIFY allBallsChanged)
    Q_PROPERTY(double tableWidth READ getTableWidth CONSTANT)
    Q_PROPERTY(double tableHeight READ getTableHeight CONSTANT)
    Q_PROPERTY(int state READ getState NOTIFY stateChanged)
    Q_PROPERTY(Cue* cue READ getCue CONSTANT)
    Q_PROPERTY(double bordureWidth READ getBordureWidth CONSTANT)


private:
    std::vector<Ball*> allBalls;
    Table poolTable;
    Cue myCue;
    PhysicsEngine physics;
    GameState state;

    int score;
    bool isFoul;
    bool isPaused = false;
    int currentMode = 15; // Mémorise le mode de jeu choisi

public:
    explicit GameManager(QObject *parent = nullptr);
    ~GameManager();

    Q_INVOKABLE void shoot(double power, double angle);
    Q_INVOKABLE void placeWhiteBall(double x, double y);
    Q_INVOKABLE void setPaused(bool p);
    Q_INVOKABLE void resetGame();
    Q_INVOKABLE void startGame(int mode); // Remplace resetGame() pour le QML



    // gets
    int getScore() const { return score; }
    QVariantList getAllBalls() const;
    double getTableWidth() const { return poolTable.getWidth(); }
    double getTableHeight() const { return poolTable.getHeight(); }
    int getState() const { return static_cast<int>(state); }
    Cue* getCue() { return &myCue; }
    double getBordureWidth() const {return poolTable.getBordureWidth();}

    void update();
    bool allBallsStopped() const;
    bool allBallsSunk() const;

signals:
    // 3. Les signaux de notification
    void scoreChanged();
    void allBallsChanged();
    void stateChanged();
    void playShootSound();
    void playBallCollisionSound();
    void playRailCollisionSound();
    void playPocketSound(bool isFoul, double x, double y);
    void gameOverEvent(bool isVictory, QString reason);
};

#endif // GAMEMANAGER_H
