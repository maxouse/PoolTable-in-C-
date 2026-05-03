## Developers
* **Maxence CHAUMONT**
* Professor: Stephane Derrode

## Project Description
This project is a complete pool game developed in **C++** using the **Qt/QML** framework. It features a custom physics engine, advanced audio management, and a dynamic user interface. The project was designed adhering to object-oriented programming principles and memory management best practices.

---
## Compilation and Execution (Prerequisites)
This repository contains the project's source code. To run the game, you must compile it locally:

1. Make sure you have **Qt Creator** and the **Qt 6** framework installed.
2. Clone or download this repository to your machine.
3. Open the `CMakeLists.txt` (or `.pro`) file located in the `Billard` folder using Qt Creator.
4. Configure the project with your default compiler (e.g., MinGW 64-bit).
5. Click **Run** (Green Play button) to compile and launch the interface.

## 📜 Game Rules

This game offers an arcade version inspired by classic American pool, featuring a dynamic scoring system.

**Main Objective:**
* Pocket the numbered balls to score points (+500 pts per ball).
* The **black ball (No. 8)** must strictly be pocketed **last** to win the game (+5000 pts). 

**Fouls and Penalties:**
* **Pocketing the cue ball:** This is a foul! You lose 1000 points, and the cue ball must be manually repositioned on the table using the mouse.
* **Instant Defeat:** If the black ball (8) is pocketed while there are still other numbered balls on the table, the game is instantly lost.

---

## Features

### Game Modes
* **Classic Mode (15 balls):** The full triangle is racked for a standard game.
<br><img src="Images/15boules.png" alt="Classique" width="500">

* **Practice Mode (3 balls):** A simplified mode with only 3 balls (the 1, the 2, and the black) to test trajectories.
<br><img src="Images/3boules.png" alt="3 billes" width="500">

### Physics Engine
* Ball-to-ball and ball-to-cushion collision management with impulse resolution.
* Realistic friction (table cloth drag).
* Detection of balls falling into the 6 pockets.

### Audio Experience (Sound Design)
* **Sound Layering:** Superposition of a muffled rolling sound in the rail and a crystalline "Ding" when a ball is pocketed.
* **Random Variations:** 5 different reward sounds are randomized to prevent auditory fatigue.
* **Background Music:** Integration of an adjustable musical ambiance.

### User Interface (HUD)
* Dynamic score "Popups" system displaying above the pockets.

<img src="Images/demo.gif" alt="Démo du jeu" width="500">

* Comprehensive menus: Home screen, End game menu (GameOver), and Audio settings (volume sliders).

*Home screen*

<br><img src="Images/demarrage.png" alt="Demarrage" width="500">


*Defeat screen*

<br><img src="Images/defaite.png" alt="Defaite" width="500">

*Victory screen* 

<br><img src="Images/victoire.png" alt="Victoire" width="500">


* Persistent timer and Best Score calculation during the session.

### Controls (Usage)
* **Mouse:** Rotate the cue around the cue ball.
* **Spacebar:** Hold to charge the shot power (visual gauge).
<br><img src="Images/barre.png" alt="Barre de puissance" width="500">

* **Left Click:** Lock aim / Take the shot.
* **Settings (⚙️ icon):** Access volume controls in-game. Pressing this button pauses the game.
<br><img src="Images/parametres.png" alt="Paramètres" width="500">

---

## Technical Aspects & Best Practices
* **Memory Management:** Implementation of the **Rule of Three** (destructor, copy constructor, copy assignment operator) for the `VectorN` class. Usage of Qt's parent-child tree for `QObject` objects.
* **Defensive Programming:** Use of **exceptions** (`std::invalid_argument`, `std::out_of_range`) to secure vector manipulations and memory accesses.
* **Code Clarity:** Modular breakdown (GameManager, PhysicsEngine, Ball, Table, Cue) and use of signals/slots for C++/QML communication.

---

## ⚠️ Challenges Encountered
* **Audio Decoding:** Difficulties with the `QSoundEffect` engine and certain FFmpeg libraries on Windows (MinGW). Solution: Migrated to reading local out-of-resource files and cleaning metadata via Audacity.
* **QML Scoping:** ID conflicts during popup animations causing the green felt to visually disappear. Resolved by strict isolation of animation `target`s.
* **Static Collisions:** Issue with balls overlapping/clipping. Resolved by adding a geometric separation step (overlap resolution) before calculating velocities.

---

## Completion Status
The project is **Completed**. 

---

## Architecture Evolution (Object-Oriented Design)

During development, the project's software architecture was heavily reworked to meet academic requirements (strict memory management, code clarity) and to transition to a more modern interface. 

Here is the comparison between our initial design and the final class diagram:

### 1. Preliminary UML Diagram (Initial)
<img src="Images/uml1.png" alt="UML Initial" width="700">
*The starting architecture*

### 2. Final UML Diagram (Implemented)
<img src="Images/uml2.png" alt="UML Final" width="700">
*The final architecture, integrated into Qt/QML with strict memory management.*

### 🔄 The 4 Major Architectural Changes

* **Migration from SFML to the Qt framework:** Initially designed for SFML (with a dedicated `Renderer` class), the project migrated to **Qt/QML**. The main classes (`GameManager`, `Cue`, `Ball`, `Table`) now all inherit from `QObject`. This allowed delegating graphical rendering to the QML engine and implementing a robust **Signals/Slots** system for communication between the C++ logic and the user interface.
* **Creation of a "Homegrown" Math Engine (`VectorN`):** To eliminate the dependency on SFML's `sf::Vector2f` structure (and meet project requirements), I developed the `VectorN` class from scratch. This class manages dynamic arrays and strictly adheres to the **Rule of Three** (Destructor, Copy Constructor, Copy Assignment Operator) to prevent any memory leaks during physics calculations.
* **Enhancement of the Main Controller (`GameManager`):** Originally planned as a simple event loop (`init`, `update`), the `GameManager` evolved into a complex state machine. It manages scoring, fouls, game modes, and exposes methods that can be called directly from the visual interface (e.g., `shoot()`, `placeWhiteBall()`).
* **Relationship Rigor (Composition vs. Aggregation):** The final diagram accurately reflects the memory lifecycle:
    * **Composition:** The `GameManager` inherently owns the `Table`, `Cue`, and `PhysicsEngine`. If the game stops, these components are destroyed with it.
    * **Aggregation:** The balls (`Ball`) are dynamically instantiated via pointers. The `GameManager` manages this lifecycle by leveraging Qt's native parent-child tree (`new Ball(this)`).
