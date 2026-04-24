import QtQuick
import QtQuick.Window
import QtMultimedia

Window {
    id: visualWindow
    width: 800
    height: 500
    visible: true
    title: "Billard Pro Max"
    color: "#333"

    // ====================================================
    // SYSTÈME DE TIR ET VARIABLES GLOBALES
    // ====================================================
    property bool isAimingLocked: false
    property real lockedAngle: 0
    property real currentPower: 0


    property real maxPower: 1200
    property real powerGainPerClick: 150
    property real powerDecayRate: 5

    property bool isVictory: false
    property string gameOverReason: ""
    property bool showMainMenu: true
    property int selectedMode: 15

    // --- VARIABLES POUR LE SON ET LES STATS ---
    property int timePlayed: 0
    property int bestScore: 0
    property bool showSettings: false
    property real sfxVol: 1.0
    property real musicVol: 0.5

    ListModel { id: scorePopups }

    // Chronomètre
    // Quand on ouvre/ferme les paramètres, on met le jeu en pause
        onShowSettingsChanged: {
            vueObjetJeu.setPaused(showSettings)
            if (showSettings) {
                isAimingLocked = false // On annule la visée en cours
                currentPower = 0       // On vide la barre de puissance
            }
        }

        // Le chrono s'arrête si GameOver OU si les paramètres sont ouverts
        Timer {
            interval: 1000
            running: vueObjetJeu.state !== 2 && !showSettings
            repeat: true
            onTriggered: timePlayed++
        }

    function formatTime(seconds) {
        let m = Math.floor(seconds / 60);
        let s = seconds % 60;
        return (m < 10 ? "0" + m : m) + ":" + (s < 10 ? "0" + s : s);
    }

    // Raccourci global pour la touche Espace
    Shortcut {
            sequence: "Space"
            autoRepeat: false
            onActivated: {
                // La touche Espace ne marche QUE si on vise ET que le menu est fermé
                if (isAimingLocked && !showSettings) {
                    currentPower = Math.min(currentPower + powerGainPerClick, maxPower)
                }
            }
        }

        Timer {
            interval: 16
            repeat: true
            // Le minuteur s'arrête si le menu est ouvert
            running: isAimingLocked && !showSettings
            onTriggered: {
                if (currentPower > 0) {
                    currentPower = Math.max(currentPower - powerDecayRate, 0)
                }
            }
        }

    // Le minuteur qui vide la barre progressivement
    Timer {
        interval: 16
        repeat: true
        running: isAimingLocked
        onTriggered: {
            if (currentPower > 0) {
                currentPower = Math.max(currentPower - powerDecayRate, 0)
            }
        }
    }

    // ====================================================
    // L'INTERFACE UTILISATEUR (HUD)
    // ====================================================

    // ---  BOUTON PARAMÈTRES ---
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 15
        width: 40; height: 40; radius: 20
        color: "#444"; border.color: "#888"; border.width: 2
        z: 90
        Text { anchors.centerIn: parent; text: "⚙️"; font.pixelSize: 22 }
        MouseArea { anchors.fill: parent; onClicked: showSettings = !showSettings }
    }

    Text {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 15
            text: "Score: " + vueObjetJeu.score
            color: "#f1c40f"
            font.family: "Impact"
            font.pixelSize: 36
            font.letterSpacing: 1

            z: 100
        }

    Text {
        anchors.centerIn: parent
        text: "FAUTE !\nCliquez pour replacer la bille blanche."
        color: "red"
        font.pixelSize: 40
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        visible: vueObjetJeu.state === 3 // 3 = FoulPlacement
        z: 150

        // Ombre pour la lisibilité
        Rectangle {
            anchors.fill: parent
            anchors.margins: -10
            color: "#88000000"
            radius: 5
            z: -1
        }
    }

    // ====================================================
    // LE CADRE EN BOIS DÉCORATIF
    // ====================================================
    Rectangle {
        id: tableFrame
        anchors.centerIn: parent

        // La marge de bois autour de la table de jeu
        property real woodMargin: 25

        width: vueObjetJeu.tableWidth + woodMargin * 2
        height: vueObjetJeu.tableHeight + woodMargin * 2
        radius: 15

        // Dégradé de bois de rose
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#6a2e22" }
            GradientStop { position: 1.0; color: "#4e231b" }
        }
        border.color: "#3e2723"
        border.width: 2
        z: 20

        // --- LES DIAMANTS ---
        // Haut
        Repeater {
            model: 3
            Rectangle {
                width: 8; height: 8; radius: 4; color: "#e0c090"; border.color: "#b09060"; border.width: 1
                x: tableFrame.woodMargin + (visualTable.width / 4) * (index + 1) - width / 2
                y: tableFrame.woodMargin / 2 - height / 2
            }
        }

        // Bas
        Repeater {
            model: 3
            Rectangle {
                width: 8; height: 8; radius: 4; color: "#e0c090"; border.color: "#b09060"; border.width: 1
                x: tableFrame.woodMargin + (visualTable.width / 4) * (index + 1) - width / 2
                y: tableFrame.height - (tableFrame.woodMargin / 2) - height / 2
            }
        }

        // Gauche
        Repeater {
            model: 2
            Rectangle {
                width: 8; height: 8; radius: 4; color: "#e0c090"; border.color: "#b09060"; border.width: 1
                x: tableFrame.woodMargin / 2 - width / 2
                y: tableFrame.woodMargin + (visualTable.height / 3) * (index + 1) - height / 2
            }
        }

        // Droite
        Repeater {
            model: 2
            Rectangle {
                width: 8; height: 8; radius: 4; color: "#e0c090"; border.color: "#b09060"; border.width: 1
                x: tableFrame.width - (tableFrame.woodMargin / 2) - width / 2
                y: tableFrame.woodMargin + (visualTable.height / 3) * (index + 1) - height / 2
            }
        }

        // ====================================================
        // LA TABLE PHYSIQUE
        // ====================================================
        Rectangle {
            id: visualTable
            anchors.centerIn: parent
            width: vueObjetJeu.tableWidth
            height: vueObjetJeu.tableHeight

            // LA BANDE VERTE DE REBOND
            color: "#1b5e20"
            radius: 12
            clip: false

            // LE TAPIS DE JEU
            Rectangle {
                id: feltArea
                anchors.fill: parent
                anchors.margins: vueObjetJeu.bordureWidth
                radius: 5
                z: 0

                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#4caf50" }
                    GradientStop { position: 1.0; color: "#2e7d32" }
                }
            }

            // --- LES TROUS ---
            Repeater {
                model: [
                    {cx: vueObjetJeu.bordureWidth, cy: vueObjetJeu.bordureWidth, ang: 135},
                    {cx: visualTable.width / 2, cy: vueObjetJeu.bordureWidth, ang: 90},
                    {cx: visualTable.width - vueObjetJeu.bordureWidth, cy: vueObjetJeu.bordureWidth, ang: 45},
                    {cx: vueObjetJeu.bordureWidth, cy: visualTable.height - vueObjetJeu.bordureWidth, ang: -135},
                    {cx: visualTable.width / 2, cy: visualTable.height - vueObjetJeu.bordureWidth, ang: -90},
                    {cx: visualTable.width - vueObjetJeu.bordureWidth, cy: visualTable.height - vueObjetJeu.bordureWidth, ang: -45}
                ]
                delegate: Item {
                    width: 50; height: 50
                    x: modelData.cx - width / 2
                    y: modelData.cy - height / 2
                    z: 1

                    rotation: modelData.ang

                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#111" }
                            GradientStop { position: 1.0; color: "#080808" }
                        }
                        border.color: "#000000"; border.width: 1

                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            anchors.margins: 1
                            border.color: "#000000"; border.width: 3
                            color: "transparent"
                            opacity: 0.6
                        }
                    }
                }
            }

            // --- LES BILLES ---
            Repeater {
                model: vueObjetJeu.allBalls
                delegate: Item {
                    width: modelData.radius * 2
                    height: width
                    x: modelData.x - modelData.radius
                    y: modelData.y - modelData.radius
                    z: 2

                    opacity: modelData.isSunk ? 0.0 : 1.0
                    Behavior on opacity { NumberAnimation { duration: 200 } }

                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: modelData.isWhite ? "#ffffff" : modelData.color

                        Rectangle {
                            width: parent.width * 0.55
                            height: width
                            radius: width / 2
                            color: "white"
                            anchors.centerIn: parent
                            visible: modelData.number > 0

                            Text {
                                anchors.fill: parent
                                anchors.margins: 1
                                text: modelData.number
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                color: "black"
                                font.bold: true
                                font.pixelSize: 100
                                fontSizeMode: Text.Fit
                                minimumPixelSize: 5
                            }
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#00000000" }
                            GradientStop { position: 1.0; color: "#aa000000" }
                        }
                    }

                    Rectangle {
                        width: parent.width * 0.6; height: parent.height * 0.35
                        radius: parent.width
                        color: "#88ffffff"
                        x: parent.width * 0.1; y: parent.height * 0.05
                        rotation: -25
                    }
                }
            }

            // --- SYSTÈME DE POPUPS DE SCORE ---

            Repeater {
                            model: scorePopups
                            delegate: Text {
                                // Plus besoin d'ID ici !
                                x: posX - width / 2
                                y: posY
                                text: val > 0 ? "+" + val : val
                                color: col
                                rotation: rot
                                font.family: "Impact"; font.pixelSize: 32; font.bold: true
                                style: Text.Outline; styleColor: "black"
                                z: 500

                                ParallelAnimation {
                                    running: true
                                    // On enlève les 'target', l'animation s'applique au texte par défaut
                                    NumberAnimation { property: "y"; to: posY - 100; duration: 1200; easing.type: Easing.OutCubic }
                                    NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 1200 }
                                    onFinished: scorePopups.remove(index)
                                }
                            }
                        }
            // --- LA QUEUE DE BILLARD ---
            Item {
                            id: cueContainer
                            readonly property var whiteBall: vueObjetJeu.allBalls.length > 0 ? vueObjetJeu.allBalls[0] : null

                            // Ajout de "&& !showSettings" pour cacher la queue
                            visible: whiteBall && vueObjetJeu.state === 0 && !showSettings
                            z: 3
                Item {
                    id: cueStick
                    x: cueContainer.whiteBall ? cueContainer.whiteBall.x : 0
                    y: cueContainer.whiteBall ? cueContainer.whiteBall.y - 3 : 0
                    width: 300
                    height: 6
                    transformOrigin: Item.Left
                    transform: [
                        Translate { x: 25 },
                        Rotation {
                            origin.x: 0
                            origin.y: 3
                            angle: isAimingLocked ? (lockedAngle * 180 / Math.PI) : Math.atan2(
                                mouseArea.mouseY - (cueStick.y + 3),
                                mouseArea.mouseX - cueStick.x
                            ) * 180 / Math.PI
                        }
                    ]
                    Rectangle {
                        x: 0; y: 1; width: 4; height: 4
                        radius: 2; color: "#1e88e5"
                    }
                    Rectangle {
                        x: 2; y: 1; width: 12; height: 4
                        color: "#fdfbf7"; border.color: "#d7ccc8"; border.width: 1
                    }
                    Rectangle {
                        x: 14; y: 1; width: 140; height: 4
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#f5e3c3" }
                            GradientStop { position: 1.0; color: "#d2b48c" }
                        }
                    }
                    Rectangle {
                        x: 154; y: 0.5; width: 6; height: 5
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#ffffff" }
                            GradientStop { position: 0.5; color: "#95a5a6" }
                            GradientStop { position: 1.0; color: "#7f8c8d" }
                        }
                    }
                    Rectangle {
                        x: 160; y: 0; width: 140; height: 6
                        radius: 1
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#4e342e" }
                            GradientStop { position: 0.3; color: "#212121" }
                            GradientStop { position: 0.8; color: "#212121" }
                            GradientStop { position: 1.0; color: "#111111" }
                        }
                    }
                    Rectangle {
                        x: 14; y: 8; width: 280; height: 4
                        color: "black"; opacity: 0.2; radius: 2; z: -1
                    }
                }
            }

            // --- ZONE DE CLIC ---
            MouseArea {
                id: mouseArea
                anchors.fill: parent
                hoverEnabled: true

                enabled: !showSettings

                onClicked: {
                    if (vueObjetJeu.state === 0) {
                        let wb = vueObjetJeu.allBalls[0]

                        if (!isAimingLocked) {
                            lockedAngle = Math.atan2(mouseY - wb.y, mouseX - wb.x)
                            isAimingLocked = true
                            currentPower = 0
                        } else {
                            let finalPower = Math.max(currentPower, 50)
                            vueObjetJeu.shoot(finalPower, lockedAngle + Math.PI)
                            isAimingLocked = false
                            currentPower = 0
                        }
                    }
                    else if (vueObjetJeu.state === 3) {
                        vueObjetJeu.placeWhiteBall(mouseX, mouseY)
                    }
                }
            }
        } // Fin de la Table Physique
    } // Fin du Cadre en Bois

    // ====================================================
        // MOTEUR AUDIO
        // ====================================================

        // Musique de fond (toujours active)
        MediaPlayer {
            id: bgMusic
            source: "file:sounds/music.mp3"
            audioOutput: AudioOutput { volume: musicVol }
            loops: MediaPlayer.Infinite
            Component.onCompleted: bgMusic.play()
        }

        // Sons de base
        SoundEffect { id: sfxShoot; source: "file:sounds/tir.wav"; volume: sfxVol }
        SoundEffect { id: sfxBallHit; source: "file:sounds/bille_bille.wav"; volume: sfxVol * 0.7 }
        SoundEffect { id: sfxRailHit; source: "file:sounds/bille_bande.wav"; volume: sfxVol * 0.4 }

        // Sons des trous
        SoundEffect { id: sfxFoulPocket; source: "file:sounds/trou_faute.wav"; volume: sfxVol }

        // NOUVEAU : Le son de roulement qui joue TOUJOURS
        SoundEffect { id: sfxPocketRoll; source: "file:sounds/trou.wav"; volume: sfxVol }

        // NOUVEAU : Le lecteur pour les 5 Dings de score
        SoundEffect { id: sfxScorePocket; volume: sfxVol }

        Connections {
            target: vueObjetJeu

            function onPlayShootSound() { sfxShoot.play() }
            function onPlayBallCollisionSound() { sfxBallHit.play() }
            function onPlayRailCollisionSound() { sfxRailHit.play() }

            function onPlayPocketSound(isFoul, ballX, ballY) {
                        // 1. Son de roulement systématique
                        sfxPocketRoll.play()

                        // 2. Gestion des sons et du score visuel
                        if (isFoul) {
                            sfxFoulPocket.play()
                            // Popup rouge pour la faute
                            scorePopups.append({
                                posX: ballX, posY: ballY,
                                val: -1000,
                                col: "#ff4757", // Rouge flash
                                rot: (Math.random() * 40) - 20 // Rotation aléatoire lisible
                            })
                        } else {
                            let randomNum = Math.floor(Math.random() * 5) + 1
                            sfxScorePocket.source = "file:sounds/ding_" + randomNum + ".wav"
                            sfxScorePocket.play()

                            // Calcul des points (5000 pour la 8 en dernier, 500 sinon)
                            let pts = (vueObjetJeu.state === 2) ? 5000 : 500

                            // Popup de couleur aléatoire
                            let colors = ["#2ecc71", "#f1c40f", "#3498db", "#9b59b6", "#1abc9c"]
                            scorePopups.append({
                                posX: ballX, posY: ballY,
                                val: pts,
                                col: colors[Math.floor(Math.random() * colors.length)],
                                rot: (Math.random() * 40) - 20
                            })
                        }
                    }

            function onGameOverEvent(victoire, raison) {
                visualWindow.isVictory = victoire
                gameOverReason = raison
            }
        }

    // ====================================================
    // LA JAUGE DE PUISSANCE VISUELLE
    // ====================================================
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.margins: 25
        width: 500
        height: 35
        color: "#222"
        border.color: "#888"
        border.width: 3
        radius: 17
        visible: isAimingLocked
        z: 50

        Rectangle {
            x: 3; y: 3
            height: parent.height - 6
            width: (currentPower / maxPower) * (parent.width - 6)
            radius: 14
            color: currentPower > maxPower * 0.8 ? "#e74c3c" : (currentPower > maxPower * 0.5 ? "#f1c40f" : "#2ecc71")
        }

        Text {
            anchors.centerIn: parent
            text: "SPAM ESPACE = CHARGER   |   CLIC = TIRER"
            color: "white"
            font.bold: true
            font.pixelSize: 14
            style: Text.Outline
            styleColor: "black"
        }
    }

    // ====================================================
    // --- MENU PARAMÈTRES (Sons & Musique) ---
    // ====================================================
    Rectangle {
        anchors.centerIn: parent
        width: 320; height: 220
        color: "#dd000000"; radius: 10; border.color: "white"; border.width: 2
        z: 100
        visible: showSettings

        Column {
            anchors.centerIn: parent
            spacing: 25

            Text { text: "PARAMÈTRES AUDIO"; color: "white"; font.bold: true; font.pixelSize: 18; anchors.horizontalCenter: parent.horizontalCenter }

            Row {
                spacing: 15
                Text { text: "Effets :"; color: "white"; font.pixelSize: 16; width: 70 }
                Item {
                    width: 180; height: 20
                    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 8; color: "#555"; radius: 4; Rectangle { width: sfxVol * parent.width; height: 8; color: "#2ecc71"; radius: 4 } }
                    MouseArea { anchors.fill: parent; onPositionChanged: (m) => { if(m.buttons) sfxVol = Math.max(0, Math.min(1, m.x / width)) }; onClicked: (m) => sfxVol = Math.max(0, Math.min(1, m.x / width)) }
                }
            }

            Row {
                spacing: 15
                Text { text: "Musique :"; color: "white"; font.pixelSize: 16; width: 70 }
                Item {
                    width: 180; height: 20
                    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 8; color: "#555"; radius: 4; Rectangle { width: musicVol * parent.width; height: 8; color: "#3498db"; radius: 4 } }
                    MouseArea { anchors.fill: parent; onPositionChanged: (m) => { if(m.buttons) musicVol = Math.max(0, Math.min(1, m.x / width)) }; onClicked: (m) => musicVol = Math.max(0, Math.min(1, m.x / width)) }
                }
            }

            Rectangle {
                width: 100; height: 35; color: "#e74c3c"; radius: 5; anchors.horizontalCenter: parent.horizontalCenter
                Text { anchors.centerIn: parent; text: "Fermer"; color: "white"; font.bold: true }
                MouseArea { anchors.fill: parent; onClicked: showSettings = false }
            }
        }
    }

    // ====================================================
    // --- ÉCRAN DE FIN (GAME OVER) ---
    // ====================================================
    Rectangle {
        anchors.fill: parent
        color: "#ee000000"
        z: 110
        visible: vueObjetJeu.state === 2 // 2 = GameOver

        onVisibleChanged: {
            if (visible && vueObjetJeu.score > bestScore) {
                bestScore = vueObjetJeu.score
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 25

            // Le titre qui change de couleur selon la victoire ou défaite
                        Text {
                            text: isVictory ? "VICTOIRE !" : "DÉFAITE"
                            color: isVictory ? "#2ecc71" : "#e74c3c"
                            font.pixelSize: 60; font.bold: true; font.family: "Impact"
                            anchors.horizontalCenter: parent.horizontalCenter
                        }

                        // La raison exacte envoyée par le C++
                        Text {
                            text: gameOverReason
                            color: "white"
                            font.pixelSize: 22
                            font.italic: true
                            anchors.horizontalCenter: parent.horizontalCenter
                        }


            Text { text: "Score Final : " + vueObjetJeu.score; color: "white"; font.pixelSize: 32; anchors.horizontalCenter: parent.horizontalCenter }
            Text { text: "Meilleur Score : " + bestScore; color: "#2ecc71"; font.pixelSize: 26; anchors.horizontalCenter: parent.horizontalCenter }
            Text { text: "Temps de jeu : " + formatTime(timePlayed); color: "#3498db"; font.pixelSize: 26; anchors.horizontalCenter: parent.horizontalCenter }

            Item { width: 1; height: 10 }

            // --- LE BOUTON REJOUER ---
                        Rectangle {
                            width: 200
                            height: 50
                            color: "#27ae60"
                            radius: 10
                            anchors.horizontalCenter: parent.horizontalCenter

                            Text {
                                anchors.centerIn: parent
                                text: "REJOUER"
                                color: "white"
                                font.bold: true
                                font.pixelSize: 20
                            }

                            MouseArea {
                                                            anchors.fill: parent
                                                            onClicked: {
                                                                timePlayed = 0;
                                                                vueObjetJeu.startGame(selectedMode); // On utilise le mode choisi !
                                                            }
                                                        }
                            }
                        }
        }

    // ====================================================
        // ÉCRAN D'ACCUEIL (MENU PRINCIPAL)
        // ====================================================
        Rectangle {
            id: mainMenu
            anchors.fill: parent
            color: "#ee000000"
            z: 400
            visible: showMainMenu

            Column {
                anchors.centerIn: parent
                spacing: 30

                Text { text: "BILLARD PRO MAX"; color: "#f1c40f"; font.pixelSize: 60; font.bold: true; font.family: "Impact"; anchors.horizontalCenter: parent.horizontalCenter }

                Row {
                    spacing: 20
                    anchors.horizontalCenter: parent.horizontalCenter

                    // Bouton 15 Billes
                    Rectangle {
                        width: 250; height: 60; color: "#2980b9"; radius: 10
                        Text { anchors.centerIn: parent; text: "MODE CLASSIQUE (15)"; color: "white"; font.bold: true; font.pixelSize: 20 }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                selectedMode = 15;
                                timePlayed = 0;
                                vueObjetJeu.startGame(15);
                                showMainMenu = false;
                            }
                        }
                    }

                    // Bouton 3 Billes
                    Rectangle {
                        width: 250; height: 60; color: "#e74c3c"; radius: 10
                        Text { anchors.centerIn: parent; text: "MODE ENTRAÎNEMENT (3)"; color: "white"; font.bold: true; font.pixelSize: 20 }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                selectedMode = 3;
                                timePlayed = 0;
                                vueObjetJeu.startGame(3);
                                showMainMenu = false;
                            }
                        }
                    }
                }
            }
        }
}
