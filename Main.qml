import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
// import QtGraphicalEffects 1.15
import Qt5Compat.GraphicalEffects // Using kdeqt5-compat package


Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#1e1e2e"

    // ╔══════════════════════════════════════════════════════════════════════╗
    // ║  GLOBAL DESIGN VARIABLES — edit here to restyle everything at once  ║
    // ╚══════════════════════════════════════════════════════════════════════╝

    // Colors
    readonly property string accentColor:    config.ThemeColor || "#c6a0f6"  // main accent (purple)
    readonly property string textPrimary:    config.TextColor  || "#cdd6f4"  // bright text
    readonly property string textMuted:      '#b8bdd0'                       // secondary text
    readonly property string textDim:        '#6c6e76'                       // inactive/dim

    // Card
    readonly property string cardBg:         "#F21a1830"   // card fill opacity ~95%  (AA = hex alpha)
    readonly property int    cardWidth:      400           // login panel width in px
    readonly property int    cardPadH:       36            // horizontal inner padding
    readonly property int    cardPadV:       44            // vertical inner padding (top & bottom)
    readonly property real   cardOpacity:     0.8            //opacity of the card box

    // Input fields
    readonly property string inputBg:        "#D411111b"   // input fill ~83% opaque

    // Background dim (0.0 = no dim, 1.0 = fully black)
    readonly property real   overlayOpacity: 0.25

    // Clock / date opacity (separate from card — lower = more ghostly)
    readonly property real   clockOpacity:   0.9

    // Font sizes
    readonly property int    clockSize:      96   // hh:mm display
    readonly property int    dateSize:       18   // "MONDAY, 23 JUNE"
    readonly property int    weekdaySize:    32   // weekday in card header

    // Fonts
    FontLoader { id: anuratiFont; source: "/usr/share/fonts/TTF/Anurati-Regular.otf" }
    readonly property string fontDisplay: anuratiFont.name   // Anurati for headings
    readonly property string fontBody:    "sans-serif"       // system font for body/clock

    // Wallpaper chooser
    property var wallpaperList: [
        // "file:///usr/share/sddm/themes/custom/wallpapers/raiden.jpg",
        // "file:///usr/share/sddm/themes/custom/wallpapers/camellya.jpg",
        // "file:///usr/share/sddm/themes/custom/wallpapers/raiden_light.png",
        // "file:///usr/share/sddm/themes/custom/wallpapers/yelan.png",
       // "file:///usr/share/sddm/themes/custom/wallpapers/raiden.jpg"
        Qt.resolvedUrl("wallpapers/raiden.jpg"),
        Qt.resolvedUrl("wallpapers/camellya.jpg"),
        Qt.resolvedUrl("wallpapers/raiden_light.png"),
        Qt.resolvedUrl("wallpapers/yelan.png")
    ]
    
    property int currentBgIndex: 0

    // Primary Image Layer
    Image {
        id: bgPrimary
        source: root.wallpaperList[root.currentBgIndex]
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        opacity: 1.0

        Behavior on opacity {
            NumberAnimation { duration: 1500; easing.type: Easing.InOutQuad }
        }
    }

    // Secondary Fade-bridge Image Layer
    Image {
        id: bgSecondary
        source: ""
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        opacity: 0.0

        Behavior on opacity {
            NumberAnimation { duration: 1500; easing.type: Easing.InOutQuad }
        }
    }

    // Rotational State Controller Timer
    Timer {
        interval: 15000 // 30000ms = 30 seconds
        running: root.wallpaperList.length > 1
        repeat: true
        
        onTriggered: {
            // Calculate next image index loop target
            var nextIndex = (root.currentBgIndex + 1) % root.wallpaperList.length;
            
            if (bgPrimary.opacity === 1.0) {
                // Stage the next image into the secondary container and swap opacities
                bgSecondary.source = root.wallpaperList[nextIndex];
                bgPrimary.opacity = 0.0;
                bgSecondary.opacity = 1.0;
            } else {
                // Stage back into primary container and switch back
                bgPrimary.source = root.wallpaperList[nextIndex];
                bgSecondary.opacity = 0.0;
                bgPrimary.opacity = 1.0;
            }
            
            root.currentBgIndex = nextIndex;
        }
    }

    // ── Background image ──────────────────────────────────────────────────
    // Image {
    //     source: config.Background || "raiden.jpg"
    //     anchors.fill: parent
    //     fillMode: Image.PreserveAspectCrop
    // }

    // Dim overlay — keeps UI legible over bright wallpapers
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: root.overlayOpacity
    }

    // ── Clock panel — fills everything left of the card ───────────────────
    Item {
        id: clockPanel
        anchors {
            left: parent.left
            right: mainCard.left
            top: parent.top
            bottom: parent.bottom
        }

        // Decorative rings
        Rectangle {
            anchors.centerIn: parent
            width: 520; height: 520; radius: 260
            color: "transparent"
            border.color: root.accentColor; border.width: 1
            opacity: 0.06
        }
        Rectangle {
            anchors.centerIn: parent
            width: 650; height: 650; radius: 325
            color: "transparent"
            border.color: root.accentColor; border.width: 1
            opacity: 0.03
        }

        // Live clock — updates every second
        Text {
            id: clockText
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -30
            text: Qt.formatDateTime(new Date(), "hh:mm")
            font.family: root.fontBody
            font.pointSize: root.clockSize
            font.weight: Font.Light
            font.letterSpacing: -3
            color: root.textPrimary
            opacity: root.clockOpacity

            Timer {
                interval: 1000; running: true; repeat: true
                onTriggered: clockText.text = Qt.formatDateTime(new Date(), "hh:mm")
            }
        }

        // Thin accent separator under clock
        Rectangle {
            id: clockSep
            anchors.top: clockText.bottom
            anchors.topMargin: 20
            anchors.horizontalCenter: parent.horizontalCenter
            width: 200; height: 1
            color: root.accentColor
            opacity: root.clockOpacity * 0.6
        }

        // Date label
        Text {
            anchors.top: clockSep.bottom
            anchors.topMargin: 14
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(new Date(), "dddd, d MMMM").toUpperCase()
            font.family: root.fontDisplay
            font.pointSize: root.dateSize
            font.letterSpacing: 4
            color: root.textMuted
            opacity: root.clockOpacity
        }
    }

    // ── Right login card — full monitor height, flush to right edge ───────
    Rectangle {
        id: mainCard
        width: root.cardWidth
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        radius: 0      // flush right — no rounded corners on right edge
        color: root.cardBg
        opacity: root.cardOpacity

        // Left accent stripe
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 4
            color: root.accentColor
        }

        // Subtle left border
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1
            color: "#ffffff"
            opacity: 0.07
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: root.cardPadH
            anchors.rightMargin: root.cardPadH - 4
            anchors.topMargin: root.cardPadV
            anchors.bottomMargin: root.cardPadV
            spacing: 0

            // ── 1. Weekday heading (Anurati) ─────────────────────────────
            Text {
                text: Qt.formatDateTime(new Date(), "dddd").toUpperCase()
                font.family: root.fontDisplay
                font.pointSize: root.weekdaySize
                color: root.accentColor
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: 28
            }

            // ── 2. Avatar carousel ───────────────────────────────────────
            ListView {
                id: userList
                model: userModel
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: root.cardWidth - root.cardPadH * 2
                Layout.preferredHeight: 118
                orientation: ListView.Horizontal
                clip: true
                spacing: 18
                currentIndex: userModel.lastIndex

                delegate: Item {
                    width: 78
                    height: 110

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 8

                        Item {
                            width: 64; height: 64
                            Layout.alignment: Qt.AlignHCenter

                            Image {
                                id: avatarImg
                                source: model.icon || "assets/default-avatar.png"
                                width: 64; height: 64
                                fillMode: Image.PreserveAspectCrop
                                visible: false
                            }
                            Rectangle {
                                id: avatarMask
                                width: 64; height: 64; radius: 32
                                color: "#FF000000"; visible: false
                            }
                            OpacityMask {
                                anchors.fill: parent
                                source: avatarImg
                                maskSource: avatarMask
                            }
                            // Selection ring
                            Rectangle {
                                anchors.fill: parent; radius: 32
                                color: "transparent"
                                border.color: userList.currentIndex === index
                                    ? root.accentColor : "#26FFFFFF"
                                border.width: userList.currentIndex === index ? 2.5 : 1
                            }
                        }

                        Text {
                            text: model.name
                            color: userList.currentIndex === index
                                ? root.textPrimary : root.textDim
                            font.pointSize: 10
                            font.bold: userList.currentIndex === index
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            userList.currentIndex = index
                            usernameInput.text = model.name
                        }
                    }
                }
            }

            // Hidden username sync
            TextInput { id: usernameInput; text: userModel.lastUser; visible: false }

            Item { Layout.preferredHeight: 24 }

            // ── 3. Password field ────────────────────────────────────────
            TextField {
                id: passwordField
                placeholderText: "Password"
                echoMode: TextInput.Password
                Layout.fillWidth: true
                Layout.preferredHeight: 46
                color: root.textPrimary
                font.pointSize: 12
                leftPadding: 16

                background: Rectangle {
                    color: root.inputBg; radius: 8
                    border.color: passwordField.activeFocus ? root.accentColor : "#1AFFFFFF"
                    border.width: passwordField.activeFocus ? 1.5 : 1
                }
                onAccepted: sddm.login(usernameInput.text, passwordField.text, sessionList.currentIndex)
            }

            Item { Layout.preferredHeight: 10 }

            // ── 4. Session selector ──────────────────────────────────────
            ComboBox {
                id: sessionList
                model: sessionModel
                textRole: "name"
                Layout.fillWidth: true
                Layout.preferredHeight: 42
                currentIndex: sessionModel.lastIndex

                contentItem: Text {
                    text: sessionList.displayText
                    color: root.textMuted
                    font.pointSize: 11
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 16
                }
                background: Rectangle {
                    color: root.inputBg; radius: 8
                    border.color: "#1AFFFFFF"; border.width: 1
                }
                indicator: Text {
                    x: sessionList.width - 28
                    y: (sessionList.height - height) / 2
                    text: "▾"; color: root.textDim; font.pointSize: 10
                }
            }

            Item { Layout.preferredHeight: 14 }

            // ── 5. Unlock button ─────────────────────────────────────────
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 46
                radius: 8
                color: "#2Ec6a0f6"
                border.color: root.accentColor
                border.width: 1.5

                Text {
                    anchors.centerIn: parent
                    text: "UNLOCK"
                    color: root.accentColor
                    font.family: root.fontDisplay
                    font.pointSize: 13
                    font.letterSpacing: 3
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.login(usernameInput.text, passwordField.text, sessionList.currentIndex)
                }
            }

            // Spacer pushes power grid to bottom
            Item { Layout.fillHeight: true }

            // ── 6. Power buttons — 2×2 grid ──────────────────────────────
            GridLayout {
                columns: 2
                columnSpacing: 10
                rowSpacing: 10
                Layout.fillWidth: true

                // Sleep
                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 44; radius: 7
                    color: "#0FFFFFFF"; border.color: "#14FFFFFF"; border.width: 1
                    Text {
                        anchors.centerIn: parent
                        text: "󰤄  SLEEP"
                        color: root.textMuted; font.bold: true; font.pointSize: 9
                    }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: sddm.suspend()
                    }
                }

                // Hibernate
                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 44; radius: 7
                    color: "#0FFFFFFF"; border.color: "#14FFFFFF"; border.width: 1
                    Text {
                        anchors.centerIn: parent
                        text: "󰒲  HIBERNATE"
                        color: root.textMuted; font.bold: true; font.pointSize: 9
                    }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: sddm.hibernate()
                    }
                }

                // Restart
                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 44; radius: 7
                    color: "#0FFFFFFF"; border.color: "#14FFFFFF"; border.width: 1
                    Text {
                        anchors.centerIn: parent
                        text: "󰜉  RESTART"
                        color: "#f9e2af"; font.bold: true; font.pointSize: 9
                    }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: sddm.reboot()
                    }
                }

                // Shutdown
                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 44; radius: 7
                    color: "#26F38BA8"; border.color: "#40F38BA8"; border.width: 1
                    Text {
                        anchors.centerIn: parent
                        text: "󰐥  TURN OFF"
                        color: "#f38ba8"; font.bold: true; font.pointSize: 9
                    }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: sddm.powerOff()
                    }
                }
            }
        }
    }
}
