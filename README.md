## Concepteurs
* **Maxence CHAUMONT**
* Professeur : Stephane Derrode

## Description du projet
Ce projet est un jeu de billard complet développé en **C++** avec le framework **Qt/QML**. Il intègre un moteur physique personnalisé, une gestion audio avancée et une interface utilisateur dynamique. Le projet a été conçu en respectant les principes de la programmation orientée objet et les bonnes pratiques de gestion de la mémoire.

---
## Compilation et Exécution (Prérequis)
Ce dépôt contient le code source du projet. Pour lancer le jeu, vous devez le compiler localement :

1. Assurez-vous d'avoir installé **Qt Creator** et le framework **Qt 6**.
2. Clonez ou téléchargez ce dépôt sur votre machine.
3. Ouvrez le fichier `CMakeLists.txt` (ou `.pro`) situé dans le dossier `Billard` via Qt Creator.
4. Configurez le projet avec votre compilateur par défaut (ex: MinGW 64-bit).
5. Cliquez sur **Exécuter** (Bouton Play vert) pour compiler et lancer l'interface.

## 📜 Règles du jeu

Ce jeu propose une version d'arcade inspirée du billard américain classique, avec un système de score dynamique.

**Objectif Principal :**
* Rentrez les billes numérotées dans les trous pour marquer des points (+500 pts par bille).
* La **bille noire (N°8)** doit impérativement être empochée en **tout dernier** pour remporter la victoire (+5000 pts). 

**Fautes et Pénalités :**
* **Bille blanche empochée :** C'est une faute ! Vous perdez 1000 points et la bille blanche doit être replacée manuellement sur le tapis à l'aide de la souris.
* **Défaite immédiate :** Si la bille noire (8) tombe dans un trou alors qu'il reste encore d'autres billes numérotées sur la table, la partie est instantanément perdue.

---

## Fonctionnalités

### Modes de jeu
* **Mode Classique (15 billes) :** Le triangle complet est formé pour une partie standard.
<br><img src="Images/15boules.png" alt="Classique" width="500">

* **Mode Entraînement (3 billes) :** Un mode simplifié avec seulement 3 billes (la 1, la 2 et la noire) pour tester ses trajectoires.
<br><img src="Images/3boules.png" alt="3 billes" width="500">

### Moteur Physique
* Gestion des collisions bille-bille et bille-bande avec résolution d'impulsion.
* Friction réaliste (frottement du tapis).
* Détection de la chute des billes dans les 6 trous de la table.

### Expérience Audio (Sound Design)
* **Layering sonore :** Superposition d'un son de roulement sourd dans le rail et d'un "Ding" cristallin lors d'un empochage.
* **Variations aléatoires :** 5 sons de récompense différents sont tirés au sort pour éviter la fatigue auditive.
* **Musique de fond :** Intégration d'une ambiance musicale réglable.

### Interface Utilisateur (HUD)
* Système de "Popups" de score dynamiques s'affichant au-dessus des trous.

<img src="Images/demo.gif" alt="Démo du jeu" width="500">

* Menus complets : Écran d'accueil, Menu de fin (GameOver) et Paramètres audio (sliders de volume).

*Ecran d'accueil*

<br><img src="Images/demarrage.png" alt="Demarrage" width="500">


*Ecran de défaite*

<br><img src="Images/defaite.png" alt="Defaite" width="500">

*Ecran de victoire* 

<br><img src="Images/victoire.png" alt="Victoire" width="500">


* Chronomètre et calcul du Meilleur Score (Best Score) persistants pendant la session.

### Commandes (Usage)
* **Souris :** Faire pivoter la queue autour de la bille blanche.
* **Barre Espace :** Maintenir pour charger la puissance de tir (jauge visuelle).
<br><img src="Images/barre.png" alt="Barre de puissance" width="500">

* **Clic gauche :** Verrouiller la visée / Déclencher le tir.
* **Paramètres (icône ⚙️) :** Accès aux réglages de volume en plein jeu. Appuyer sur ce bouton met le jeu en pause.
<br><img src="Images/parametres.png" alt="Paramètres" width="500">

---

## Aspects Techniques & Bonnes Pratiques
* **Gestion de la mémoire :** Implémentation de la **Règle des 3** (destructeur, constructeur de recopie, opérateur d'affectation) pour la classe `VectorN`. Utilisation de l'arbre parent-enfant de Qt pour les objets `QObject`.
* **Programmation Défensive :** Utilisation d'**exceptions** (`std::invalid_argument`, `std::out_of_range`) pour sécuriser les manipulations de vecteurs et les accès mémoire.
* **Clarté du code :** Découpage modulaire (GameManager, PhysicsEngine, Ball, Table, Cue) et utilisation de signaux/slots pour la communication C++/QML.

---

## ⚠️ Problèmes rencontrés
* **Décodage Audio :** Difficultés avec le moteur `QSoundEffect` et certaines bibliothèques FFmpeg sous Windows (MinGW). Solution : Migration vers une lecture de fichiers locaux hors-ressources avec nettoyage des métadonnées via Audacity.
* **Portée QML (Scoping) :** Conflit d'ID lors des animations de popups entraînant la disparition visuelle du tapis vert. Résolu par une isolation stricte des `target` d'animation.
* **Collisions Statiques :** Problème de billes qui s'interpénètrent. Résolu par l'ajout d'une étape de séparation géométrique (overlap) avant le calcul des vitesses.

---

## État de finalisation
Le projet est **Terminé**. 

---

## Évolution de l'Architecture (Conception Orientée Objet)

Au cours du développement, l'architecture logicielle du projet a été profondément remaniée pour répondre aux exigences académiques (gestion stricte de la mémoire, clarté du code) et pour basculer sur une interface plus moderne. 

Voici la comparaison entre notre conception initiale et le diagramme de classes final :

### 1. Diagramme UML Prévisionnel (Initial)
<img src="Images/uml1.png" alt="UML Initial" width="700">
*L'architecture de départ*

### 2. Diagramme UML Final (Réalisé)
<img src="Images/uml2.png" alt="UML Final" width="700">
*L'architecture finale, intégrée sous Qt/QML avec une stricte gestion de la mémoire.*

### 🔄 Les 4 grands changements architecturaux

* **Migration de SFML vers le framework Qt :** Initialement pensé pour SFML (avec une classe `Renderer` dédiée), le projet a migré vers **Qt/QML**. Les classes principales (`GameManager`, `Cue`, `Ball`, `Table`) héritent désormais toutes de `QObject`. Cela a permis de déléguer le rendu graphique au moteur QML et de mettre en place un système de **Signaux/Slots** robuste pour la communication entre la logique C++ et l'interface utilisateur.
* **Création d'un moteur mathématique "Maison" (`VectorN`) :** Afin de supprimer la dépendance à la structure `sf::Vector2f` de SFML (et de respecter les exigences du projet), j'ai développé de zéro la classe `VectorN`. Cette classe gère des tableaux dynamiques et respecte strictement la **Règle des 3** (Destructeur, Constructeur de recopie, Opérateur d'affectation) pour éviter toute fuite de mémoire (memory leak) lors des calculs physiques.
* **Enrichissement du Contrôleur Principal (`GameManager`) :** Prévu à l'origine comme une simple boucle d'événements (`init`, `update`), le `GameManager` est devenu une véritable machine à états complexe. Il gère le score, les fautes, les modes de jeu, et expose des méthodes appelables directement depuis l'interface visuelle (ex: `shoot()`, `placeWhiteBall()`).
* **Rigueur des relations (Composition vs Agrégation) :** Le diagramme final reflète précisément le cycle de vie de la mémoire :
    * **Composition :** Le `GameManager` possède instancieusement la `Table`, la `Cue` et le `PhysicsEngine`. Si le jeu s'arrête, ces composants sont détruits avec lui.
    * **Agrégation :** Les billes (`Ball`) sont instanciées dynamiquement via des pointeurs. Le `GameManager` gère ce cycle de vie en exploitant l'arbre parent-enfant natif de Qt (`new Ball(this)`).