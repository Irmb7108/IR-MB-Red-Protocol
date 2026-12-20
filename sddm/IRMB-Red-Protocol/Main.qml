import QtQuick
import QtQuick.Controls.Basic

Rectangle {
    id: root

    width: 1366
    height: 768

    color: config.BackgroundColor || "#07090D"

    property color accent:
        config.AccentColor || "#FF3344"

    property color foreground:
        config.TextColor || "#D8DEE9"

    property color secondary:
        config.SecondaryColor || "#8995AA"

    property color fieldColor:
        config.FieldColor || "#10151F"

    property color borderColor:
        config.BorderColor || "#303747"

    property bool busy: false

    property string errorMessage: ""

    property date currentTime: new Date()

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // Authentication
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    function login() {

        if (busy)
            return

        if (username.text.trim().length === 0) {
            errorMessage = "USERNAME REQUIRED"
            username.forceActiveFocus()
            return
        }

        if (sessionBox.currentIndex < 0) {
            errorMessage = "NO SESSION SELECTED"
            return
        }

        errorMessage = ""
        busy = true

        sddm.login(
            username.text.trim(),
            password.text,
            sessionBox.currentIndex
        )
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            root.busy = false
            root.errorMessage = "AUTHENTICATION FAILED"

            password.clear()
            password.forceActiveFocus()
        }

        function onLoginSucceeded() {
            root.busy = true
            root.errorMessage = ""
            password.clear()
        }
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // Digital Clock
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: {
            root.currentTime = new Date()
        }
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // Background
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    Rectangle {
        anchors.fill: parent

        gradient: Gradient {

            GradientStop {
                position: 0.0
                color: "#06080C"
            }

            GradientStop {
                position: 0.48
                color: "#100A10"
            }

            GradientStop {
                position: 1.0
                color: "#05070B"
            }
        }
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // Top Accent Line
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    Rectangle {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter

        width: parent.width * 0.35
        height: 2

        color: root.accent

        opacity: 0.75
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // Operating System
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    Row {
        anchors.left: parent.left
        anchors.top: parent.top

        anchors.leftMargin: 32
        anchors.topMargin: 28

        spacing: 12

        Image {
            width: 23
            height: 23

            source: "images/arch-red.svg"

            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter

            text: "ARCH LINUX"

            color: root.foreground

            font.family: "DejaVu Sans Mono"
            font.pixelSize: 13
            font.bold: true
            font.letterSpacing: 2
        }
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // Clock and Date
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    Column {
        anchors.right: parent.right
        anchors.top: parent.top

        anchors.rightMargin: 32
        anchors.topMargin: 24

        spacing: 5

        Text {
            anchors.right: parent.right

            text: Qt.formatTime(
                root.currentTime,
                "HH:mm:ss"
            )

            color: root.foreground

            font.family: "DejaVu Sans Mono"
            font.pixelSize: 24
            font.letterSpacing: 2
        }

        Text {
            anchors.right: parent.right

            text: Qt.formatDate(
                root.currentTime,
                "dddd, dd MMMM"
            )

            color: root.secondary

            font.family: "DejaVu Sans Mono"
            font.pixelSize: 11
        }
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // Main Content
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    Column {
        id: mainContent

        anchors.centerIn: parent

        spacing: 14

        opacity: 0

        scale: Math.min(
            1.0,
            root.height / 650,
            root.width / 550
        )

        Component.onCompleted: {
            intro.start()
            password.forceActiveFocus()
        }

        NumberAnimation {
            id: intro

            target: mainContent
            property: "opacity"

            from: 0
            to: 1

            duration: 650

            easing.type: Easing.OutCubic
        }

        // ─── Arch Logo ───────────────

        Item {
            width: 460
            height: 105

            Image {
                anchors.centerIn: parent

                width: 94
                height: 94

                source: "images/arch-red.svg"

                fillMode: Image.PreserveAspectFit

                smooth: true

                SequentialAnimation on opacity {

                    loops: Animation.Infinite

                    NumberAnimation {
                        from: 0.68
                        to: 1.0
                        duration: 1600

                        easing.type: Easing.InOutSine
                    }

                    NumberAnimation {
                        from: 1.0
                        to: 0.68
                        duration: 1600

                        easing.type: Easing.InOutSine
                    }
                }
            }
        }

        // ─── IR-MB ASCII Logo ─────────

        Column {
            anchors.horizontalCenter: parent.horizontalCenter

            spacing: 0

            Repeater {

                model: [

                    {
                        line: "██╗██████╗        ███╗   ███╗██████╗",
                        shade: "#FF7181"
                    },

                    {
                        line: "██║██╔══██╗       ████╗ ████║██╔══██╗",
                        shade: "#FF5263"
                    },

                    {
                        line: "██║██████╔╝█████╗ ██╔████╔██║██████╔╝",
                        shade: "#FF3344"
                    },

                    {
                        line: "██║██╔══██╗╚════╝ ██║╚██╔╝██║██╔══██╗",
                        shade: "#EB2035"
                    },

                    {
                        line: "██║██║  ██║       ██║ ╚═╝ ██║██████╔╝",
                        shade: "#D11931"
                    },

                    {
                        line: "╚═╝╚═╝  ╚═╝       ╚═╝     ╚═╝╚═════╝",
                        shade: "#AE1830"
                    }
                ]

                delegate: Text {

                    required property var modelData

                    text: modelData.line
                    color: modelData.shade

                    font.family: "DejaVu Sans Mono"
                    font.pixelSize: 16

                    renderType: Text.NativeRendering
                }
            }
        }

        // ─── Greeting ────────────────

        Text {
            anchors.horizontalCenter: parent.horizontalCenter

            text: config.WelcomeText || "Hello, friend."

            color: root.secondary

            font.family: "DejaVu Sans Mono"
            font.pixelSize: 14
            font.letterSpacing: 2
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter

            width: 100
            height: 1

            color: "#632031"
        }

        // ─── Username ────────────────

        TextField {
            id: username

            anchors.horizontalCenter: parent.horizontalCenter

            width: 320
            height: 43

            text: userModel.lastUser || ""

            placeholderText: "Username"

            color: root.foreground
            placeholderTextColor: "#68758B"

            leftPadding: 17
            rightPadding: 17

            font.family: "DejaVu Sans Mono"
            font.pixelSize: 14

            selectionColor: "#A91B35"
            selectedTextColor: "#FFFFFF"

            enabled: !root.busy

            background: Rectangle {
                radius: 8

                color: root.fieldColor

                border.width: 1

                border.color: username.activeFocus
                    ? root.accent
                    : root.borderColor

                Behavior on border.color {
                    ColorAnimation {
                        duration: 160
                    }
                }
            }

            onAccepted: {
                password.forceActiveFocus()
            }

            KeyNavigation.tab: password
        }

        // ─── Password ────────────────

        TextField {
            id: password

            anchors.horizontalCenter: parent.horizontalCenter

            width: 320
            height: 43

            placeholderText: "Password"

            echoMode: TextInput.Password

            passwordCharacter: "•"

            color: root.foreground
            placeholderTextColor: "#68758B"

            leftPadding: 17
            rightPadding: 17

            selectionColor: "#A91B35"
            selectedTextColor: "#FFFFFF"

            font.family: "DejaVu Sans Mono"
            font.pixelSize: 14

            enabled: !root.busy

            background: Rectangle {
                radius: 8

                color: root.fieldColor

                border.width: 1

                border.color: password.activeFocus
                    ? root.accent
                    : root.borderColor

                Behavior on border.color {
                    ColorAnimation {
                        duration: 160
                    }
                }
            }

            onAccepted: root.login()

            onTextEdited: root.errorMessage = ""

            KeyNavigation.tab: loginButton
        }

        // ─── Login Button ────────────

        Button {
            id: loginButton

            anchors.horizontalCenter: parent.horizontalCenter

            width: 320
            height: 43

            enabled: !root.busy

            hoverEnabled: true

            onClicked: root.login()

            background: Rectangle {
                radius: 8

                color: loginButton.down
                    ? "#98162D"
                    : loginButton.hovered
                      ? "#FF3344"
                      : "#C41F38"

                Behavior on color {
                    ColorAnimation {
                        duration: 160
                    }
                }

                border.width: loginButton.activeFocus
                    ? 1 : 0

                border.color: "#FF98A4"
            }

            contentItem: Text {

                text: root.busy
                    ? "AUTHENTICATING..."
                    : "A U T H O R I Z E"

                color: "#FFFFFF"

                font.family: "DejaVu Sans Mono"
                font.pixelSize: 13
                font.bold: true

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            KeyNavigation.tab: sessionBox
        }

        // ─── Status ──────────────────

        Text {
            anchors.horizontalCenter: parent.horizontalCenter

            height: 20

            text: root.errorMessage

            color: "#FF5263"

            font.family: "DejaVu Sans Mono"
            font.pixelSize: 12
            font.letterSpacing: 1
        }
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // Session Selector
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    ComboBox {
        id: sessionBox

        anchors.left: parent.left
        anchors.bottom: parent.bottom

        anchors.leftMargin: 28
        anchors.bottomMargin: 24

        width: 215
        height: 36

        model: sessionModel
        textRole: "name"

        currentIndex: sessionModel.lastIndex >= 0
            ? sessionModel.lastIndex
            : 0

        enabled: !root.busy

        font.family: "DejaVu Sans Mono"
        font.pixelSize: 12

        palette.buttonText: root.foreground
        palette.text: root.foreground
        palette.windowText: root.foreground
        palette.base: root.fieldColor
        palette.window: root.fieldColor
        palette.highlight: "#A91B35"
        palette.highlightedText: "#FFFFFF"

        background: Rectangle {
            radius: 6

            color: root.fieldColor

            border.width: 1

            border.color: sessionBox.activeFocus
                ? root.accent
                : root.borderColor
        }
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // Footer
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom

        anchors.bottomMargin: 36

        visible: root.width > 900

        text: config.FooterText || "IR-MB // RED PROTOCOL"

        color: "#566176"

        font.family: "DejaVu Sans Mono"
        font.pixelSize: 11
        font.letterSpacing: 3
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // Power Controls
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        anchors.rightMargin: 28
        anchors.bottomMargin: 24

        spacing: 12

        Button {
            id: restartButton

            width: 92
            height: 36

            visible: sddm.canReboot
            enabled: !root.busy

            hoverEnabled: true

            onClicked: sddm.reboot()

            background: Rectangle {

                radius: 6

                color: restartButton.hovered
                    ? "#243047"
                    : "#10151F"

                border.width: 1
                border.color: "#303747"
            }

            contentItem: Text {

                text: "Restart"
                color: root.foreground

                font.family: "DejaVu Sans Mono"
                font.pixelSize: 12

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Button {
            id: powerButton

            width: 92
            height: 36

            visible: sddm.canPowerOff
            enabled: !root.busy

            hoverEnabled: true

            onClicked: sddm.powerOff()

            background: Rectangle {

                radius: 6

                color: powerButton.hovered
                    ? "#531927"
                    : "#221119"

                border.width: 1
                border.color: "#58202E"
            }

            contentItem: Text {

                text: "Power"
                color: "#FF6677"

                font.family: "DejaVu Sans Mono"
                font.pixelSize: 12

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
