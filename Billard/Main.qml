import QtQuick 2.15
import QtQuick.Window 2.15

Window {
    id: visualWindow
    width: 800
    height: 500
    visible: true
    title: "Billard Pro Max"
    color: "#333"

    // ====================================================
    // LE PLATEAU DE JEU (La table)
    // ====================================================
    Rectangle {
        id: visualTable
        anchors.centerIn: parent
        width: vueObjetJeu.tableWidth
        height: vueObjetJeu.tableHeight
        border.width: vueObjetJeu.bordureWidth

        color: "#2e7d32"
        border.color: "#5d4037"
        radius: 15

        // 1. LES TROUS
        Repeater {
            model: [
                {px: visualTable.border.width, py: visualTable.border.width},                               // Haut Gauche
                {px: visualTable.width / 2, py: visualTable.border.width},                                  // Haut Milieu
                {px: visualTable.width - visualTable.border.width, py: visualTable.border.width},           // Haut Droite
                {px: visualTable.border.width, py: visualTable.height - visualTable.border.width},          // Bas Gauche
                {px: visualTable.width / 2, py: visualTable.height - visualTable.border.width},             // Bas Milieu
                {px: visualTable.width - visualTable.border.width, py: visualTable.height - visualTable.border.width} // Bas Droite
            ]

            delegate: Rectangle {
                x: modelData.px - 20
                y: modelData.py - 20
                width: 40
                height: 40
                radius: 20
                color: "black"
                z: 1
            }
        }

        // 2. LES BILLES
        Repeater {
            model: vueObjetJeu.allBalls
            delegate: Item { // On utilise un Item global pour superposer les couches
                width: modelData.radius * 2
                height: width
                x: modelData.x - modelData.radius
                y: modelData.y - modelData.radius
                z: 2

                opacity: modelData.isSunk ? 0.0 : 1.0
                Behavior on opacity {
                    NumberAnimation { duration: 200 }
                }

                // Couche 1 : La couleur de base de la bille (venue du C++)
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: modelData.color

                    // La pastille blanche pour le numéro
                    Rectangle {
                        // Un cercle blanc deux fois plus petit que la bille
                        width: parent.width * 0.55
                        height: width
                        radius: width / 2
                        color: "white"
                        anchors.centerIn: parent

                        // On n'affiche la pastille que si le numéro est plus grand que 0 (pas sur la blanche)
                        visible: modelData.number > 0

                        Text {
                            anchors.centerIn: parent
                            text: modelData.number
                            // Taille du texte proportionnelle à la pastille
                            font.pixelSize: parent.height * 0.7
                            font.bold: true
                            color: "black"
                        }
                    }
                }

                // Couche 2 : L'ombre sphérique (Assombrit le bas et la droite)
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#00000000" } // Transparent au centre/haut
                        GradientStop { position: 1.0; color: "#aa000000" } // Noir semi-transparent en bas
                    }
                }

                // Couche 3 : Le reflet de la lumière (La "brillance" incurvée en haut à gauche)
                Rectangle {
                    width: parent.width * 0.6
                    height: parent.height * 0.35
                    radius: parent.width
                    color: "#88ffffff" // Blanc semi-transparent
                    x: parent.width * 0.1
                    y: parent.height * 0.05
                    rotation: -25
                }
            }
        }

        // 3. LA QUEUE DE BILLARD
        Item {
            id: cueContainer
            readonly property var whiteBall: vueObjetJeu.allBalls.length > 0 ? vueObjetJeu.allBalls[0] : null
            visible: whiteBall && vueObjetJeu.state === 0 // 0 = WaitPlayer
            z: 3

            Rectangle {
                id: cueStick
                x: cueContainer.whiteBall ? cueContainer.whiteBall.x : 0
                y: cueContainer.whiteBall ? cueContainer.whiteBall.y : 0
                width: 250
                height: 4
                color: "#d7ccc8"
                border.color: "#5d4037"
                transformOrigin: Item.Left

                transform: [
                    Translate { x: 25 },
                    Rotation {
                        angle: Math.atan2(
                            mouseArea.mouseY - (cueContainer.whiteBall ? cueContainer.whiteBall.y : 0),
                            mouseArea.mouseX - (cueContainer.whiteBall ? cueContainer.whiteBall.x : 0)
                        ) * 180 / Math.PI
                    }
                ]
            }
        }

        // 5. ZONE DE CLIC (Reste attachée à la table)
        MouseArea {
            id: mouseArea
            anchors.fill: parent
            hoverEnabled: true

            onClicked: {
                if (vueObjetJeu.state === 0) {
                    let wb = vueObjetJeu.allBalls[0]
                    let angle = Math.atan2(mouseY - wb.y, mouseX - wb.x)
                    vueObjetJeu.shoot(500, angle + Math.PI)
                }
                else if (vueObjetJeu.state === 3) {
                    vueObjetJeu.placeWhiteBall(mouseX, mouseY)
                }
            }
        }
    }

    // ====================================================
    // L'INTERFACE UTILISATEUR (HUD) - Enfant de visualWindow
    // ====================================================

    // Le Score en haut à droite de la fenêtre
    Text {
        anchors.top: visualWindow.top
        anchors.right: visualWindow.right
        anchors.margins: 20
        text: "Score: " + vueObjetJeu.score
        color: "#f1c40f"
        font.family: "Impact"
        font.pixelSize: 36
        font.letterSpacing: 1
        font.bold: false
    }

    // Le message de faute au centre de la fenêtre
    Text {
        anchors.centerIn: visualWindow
        text: "FAUTE !\nCliquez pour replacer la bille blanche."
        color: "red"
        font.pixelSize: 40
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        visible: vueObjetJeu.state === 3 // 3 = FoulPlacement
        z: 5
    }
}
