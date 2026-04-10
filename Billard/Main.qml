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
    // L'INTERFACE UTILISATEUR (HUD)
    // ====================================================
    Text {
        anchors.top: visualWindow.top
        anchors.right: visualWindow.right
        anchors.margins: 20
        text: "Score: " + vueObjetJeu.score
        color: "#f1c40f"
        font.family: "Impact"
        font.pixelSize: 36
        font.letterSpacing: 1
    }

    Text {
        anchors.centerIn: visualWindow
        text: "FAUTE !\nCliquez pour replacer la bille blanche."
        color: "red"
        font.pixelSize: 40
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        visible: vueObjetJeu.state === 3 // 3 = FoulPlacement
        z: 10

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

        // --- LES DIAMANTS (Maintenant visibles et dynamiques !) ---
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
        // LA TABLE PHYSIQUE (La référence C++ : 0 -> tableWidth)
        // ====================================================
        Rectangle {
            id: visualTable
            anchors.centerIn: parent
            width: vueObjetJeu.tableWidth
            height: vueObjetJeu.tableHeight

            // LA BANDE VERTE DE REBOND (Unie, pas de dégradé)
            color: "#1b5e20"
            radius: 12
            clip: true

            // LE TAPIS DE JEU
            Rectangle {
                id: feltArea
                anchors.fill: parent
                // C'est cette marge qui crée la bande visuelle sur laquelle on rebondit
                anchors.margins: vueObjetJeu.bordureWidth
                radius: 5
                z: 0

                // Dégradé diagonal de la lumière
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#4caf50" }
                    GradientStop { position: 1.0; color: "#2e7d32" }
                }
            }

            // --- LES TROUS (Coordonnées exactes du C++) ---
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
                    // On centre le trou visuel sur le point de collision du C++
                    x: modelData.cx - width / 2
                    y: modelData.cy - height / 2
                    z: 1

                    Rotation { angle: modelData.ang; origin.x: width/2; origin.y: height/2 }

                    // La cavité sombre
                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#111" }
                            GradientStop { position: 1.0; color: "#080808" }
                        }
                        border.color: "#000000"; border.width: 1

                        // Ombre intérieure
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
                    // Mapping direct 1:1 avec les positions C++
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
                                anchors.centerIn: parent
                                text: modelData.number
                                font.pixelSize: parent.height * 0.7
                                font.bold: true
                                color: "black"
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

            // --- 3. LA QUEUE DE BILLARD ---
            Item {
                id: cueContainer
                readonly property var whiteBall: vueObjetJeu.allBalls.length > 0 ? vueObjetJeu.allBalls[0] : null
                visible: whiteBall && vueObjetJeu.state === 0 // 0 = WaitPlayer
                z: 3 // Devant les billes

                // On utilise un Item comme conteneur global pour la queue
                Item {
                    id: cueStick
                    x: cueContainer.whiteBall ? cueContainer.whiteBall.x : 0
                    // On décale de -3 vers le haut car la queue fait 6px d'épaisseur au total (pour centrer le pivot)
                    y: cueContainer.whiteBall ? cueContainer.whiteBall.y - 3 : 0
                    width: 300 // Une queue un peu plus longue et élégante
                    height: 6

                    // Le pivot se fait au centre du bord gauche (la pointe)
                    transformOrigin: Item.Left

                    transform: [
                        Translate { x: 25 }, // Recul de 25px pour ne pas toucher la bille
                        Rotation {
                            angle: Math.atan2(
                                // On utilise cueStick.y + 3 pour retrouver le vrai centre (la balle)
                                mouseArea.mouseY - (cueStick.y + 3),
                                mouseArea.mouseX - cueStick.x
                            ) * 180 / Math.PI
                        }
                    ]

                    // 1. LE PROCÉDÉ (Embout avec la craie bleue)
                    Rectangle {
                        x: 0; y: 1
                        width: 4; height: 4
                        radius: 2 // Arrondi au bout
                        color: "#1e88e5" // Bleu craie
                    }

                    // 2. LA VIROLE (L'embout rigide blanc/ivoire)
                    Rectangle {
                        x: 2; y: 1 // Chevauche légèrement le bout bleu
                        width: 12; height: 4
                        color: "#fdfbf7" // Blanc ivoire
                        border.color: "#d7ccc8"
                        border.width: 1
                    }

                    // 3. LA FLÈCHE (Partie avant en bois clair)
                    Rectangle {
                        x: 14; y: 1
                        width: 140; height: 4
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#f5e3c3" } // Érable clair
                            GradientStop { position: 1.0; color: "#d2b48c" } // Ombre du bois
                        }
                    }

                    // 4. LA JONCTION (Bague métallique)
                    Rectangle {
                        x: 154; y: 0.5
                        width: 6; height: 5 // Légèrement plus épais
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#ffffff" } // Reflet métal
                            GradientStop { position: 0.5; color: "#95a5a6" }
                            GradientStop { position: 1.0; color: "#7f8c8d" }
                        }
                    }

                    // 5. LE TALON (Partie arrière en bois sombre avec poignée)
                    Rectangle {
                        x: 160; y: 0
                        width: 140; height: 6 // Encore plus épais
                        radius: 1
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#4e342e" } // Marron sombre
                            GradientStop { position: 0.3; color: "#212121" } // Grip noir
                            GradientStop { position: 0.8; color: "#212121" }
                            GradientStop { position: 1.0; color: "#111111" } // Ombre inférieure
                        }
                    }

                    // Optionnel : Une très légère ombre sous toute la queue pour l'ancrer au-dessus du tapis
                    Rectangle {
                        x: 14; y: 8 // Décalée vers le bas
                        width: 280; height: 4
                        color: "black"
                        opacity: 0.2
                        radius: 2
                        z: -1
                    }
                }
            }

            // --- ZONE DE CLIC ---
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
        } // Fin de la Table Physique
    } // Fin du Cadre en Bois
}
