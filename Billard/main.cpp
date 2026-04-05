#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>         // Indispensable pour lier C++ et QML
#include "gamemanager.h"      // Ton moteur de jeu

int main(int argc, char *argv[])
{
    // 1. Initialisation de l'application
    QGuiApplication app(argc, argv);

    // 2. Création de l'objet C++ qui gère la logique (billard, physique, score)
    // Cet objet doit exister AVANT de charger le QML
    GameManager Jeu;

    // 3. Initialisation du moteur QML
    QQmlApplicationEngine engine;

    // 4. LE PONT (Context Property)
    // On lie l'objet C++ "monJeu" au nom "vueObjetJeu" utilisable dans le code QML.
    // C'est ici que la communication s'établit selon le tutoriel.
    engine.rootContext()->setContextProperty("vueObjetJeu", &Jeu);

    // 5. CHARGEMENT DU MODULE
    // On utilise "Interface" car c'est l'URI (l'adresse) définie dans ton CMakeLists.txt.
    // On utilise "Main" car ton fichier s'appelle Main.qml.
    qRegisterMetaType<Ball*>("Ball*");
    engine.loadFromModule("Interface", "Main");

    // 6. SÉCURITÉ
    // Si la liste des objets racines est vide, le QML n'a pas chargé (erreur de chemin).
    if (engine.rootObjects().isEmpty()) {
        return -1;
    }

    // 7. Lancement de la boucle d'exécution
    return app.exec();
}
