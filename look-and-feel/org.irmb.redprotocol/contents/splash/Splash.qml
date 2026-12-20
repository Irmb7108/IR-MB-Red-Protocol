import QtQuick

Rectangle {
    id: root

    width: 1366
    height: 768

    color: "#07090D"

    property int stage: 0

    property color accent: "#FF3344"
    property color secondary: "#A91B35"
    property color foreground: "#D8DEE9"

    // ─── Background ─────────────────────

    Rectangle {
        anchors.fill: parent

        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: "#06080C"
            }

            GradientStop {
                position: 0.5
                color: "#100A10"
            }

            GradientStop {
                position: 1.0
                color: "#05070B"
            }
        }
    }

    // ─── Main Content ───────────────────

    Column {
        id: content

        anchors.centerIn: parent

        spacing: 18

        opacity: 0

        Component.onCompleted: {
            intro.start()
        }

        NumberAnimation {
            id: intro

            target: content
            property: "opacity"

            from: 0
            to: 1

            duration: 650

            easing.type: Easing.OutCubic
        }

        // ─── Arch Logo ──────────────────

        Item {
            width: 460
            height: 145

            Image {
                id: archLogo

                anchors.centerIn: parent

                width: 125
                height: 125

                source: "images/arch-red.svg"

                fillMode: Image.PreserveAspectFit

                smooth: true

                SequentialAnimation on opacity {
                    loops: Animation.Infinite

                    NumberAnimation {
                        from: 0.75
                        to: 1
                        duration: 1400
                    }

                    NumberAnimation {
                        from: 1
                        to: 0.75
                        duration: 1400
                    }
                }
            }
        }

        // ─── IR-MB ASCII Logo ───────────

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

        // ─── System Name ────────────────

        Text {
            anchors.horizontalCenter: parent.horizontalCenter

            text: "A R C H   L I N U X"

            color: "#A5B1C6"

            font.family: "DejaVu Sans Mono"
            font.pixelSize: 13
            font.letterSpacing: 3
        }

        // ─── Loading Bar ────────────────

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter

            width: 260
            height: 3

            radius: 2

            color: "#24212D"

            Rectangle {
                height: parent.height

                width: parent.width *
                    Math.min(1, Math.max(0.05, root.stage / 6))

                radius: 2

                color: root.accent

                Behavior on width {

                    NumberAnimation {
                        duration: 350

                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        // ─── Welcome Message ────────────

        Text {
            anchors.horizontalCenter: parent.horizontalCenter

            text: "Hello, friend."

            color: "#8995AA"

            font.family: "DejaVu Sans Mono"
            font.pixelSize: 14

            SequentialAnimation on opacity {
                loops: Animation.Infinite

                NumberAnimation {
                    from: 0.45
                    to: 1
                    duration: 1200
                }

                NumberAnimation {
                    from: 1
                    to: 0.45
                    duration: 1200
                }
            }
        }
    }

    // ─── Footer ─────────────────────────

    Text {
        anchors.horizontalCenter: parent.horizontalCenter

        anchors.bottom: parent.bottom
        anchors.bottomMargin: 35

        text: "I R - M B   //   R E D   P R O T O C O L"

        color: "#424B5D"

        font.family: "DejaVu Sans Mono"
        font.pixelSize: 10
        font.letterSpacing: 1
    }
}
