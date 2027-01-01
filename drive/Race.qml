import QtQuick
import "qrc:/qml/kit" as Kit

Shell {
    id: page

    function time(seconds) {
        if (!seconds || seconds < 0)
            return "";
        const minutes = Math.floor(seconds / 60);
        return minutes + ":" + (seconds - minutes * 60).toFixed(3).padStart(6, "0");
    }

    // A tyre's colour: cold, right, hot.
    function heat(celsius) {
        return celsius === undefined ? skin.rail : celsius < 65 ? "#4fa8ff" : celsius < 105 ? "#46d98a" : skin.danger;
    }

    Panels {
        id: panels

        wide: page.wide
        count: 3

        Kit.Frame {
            width: panels.cellWidth
            height: panels.cellHeight
            theme: page.skin
            title: "Timing"

            Column {
                width: parent.width
                spacing: Math.max(2, (parent.height - 4 * 88) / 3)

                Readout { width: parent.width; theme: page.skin; size: 58; label: "This lap"; value: page.time(page.car.currentLap); tone: page.skin.accent }
                Readout { width: parent.width; theme: page.skin; size: 44; label: "Last lap"; value: page.time(page.car.lastLap) }
                Readout { width: parent.width; theme: page.skin; size: 44; label: "Best lap"; value: page.time(page.car.bestLap) }
                Readout {
                    width: parent.width
                    theme: page.skin
                    size: 44
                    label: "Position, lap"
                    value: page.car.position ? "P" + page.car.position + " · " + page.car.lap : ""
                }
            }
        }

        Kit.Frame {
            width: panels.cellWidth
            height: panels.cellHeight
            theme: page.skin
            title: "Tyres"

            Text {
                anchors.centerIn: parent
                width: parent.width
                visible: page.car.tyres === undefined
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: "This game sends no tyre temperatures or lap times."
                color: page.skin.dim
                font.family: page.skin.font
                font.pixelSize: 24 * (look.textScale ?? 1)
            }

            Grid {
                id: tyres

                anchors.centerIn: parent
                visible: page.car.tyres !== undefined
                columns: 2
                columnSpacing: 80
                rowSpacing: 30

                Repeater {
                    model: 4

                    Rectangle {
                        required property int index
                        readonly property var reading: page.car.tyres?.[index]

                        width: 140
                        height: Math.min(190, (panels.cellHeight - 130) / 2)
                        radius: 24
                        color: Qt.alpha(page.heat(reading), 0.3)
                        border.width: 4
                        border.color: page.heat(reading)

                        Text {
                            anchors.centerIn: parent
                            text: page.degrees(parent.reading)
                            color: page.skin.ink
                            font.family: page.skin.font
                            font.pixelSize: 28 * (look.textScale ?? 1)
                            font.weight: Font.Bold
                        }
                    }
                }
            }
        }

        Kit.Frame {
            width: panels.cellWidth
            height: panels.cellHeight
            theme: page.skin
            title: "Grip"

            // Where the car is being pushed: braking at the top, cornering to the sides.
            Item {
                id: circle

                readonly property real size: Math.min(parent.width, parent.height)
                function within(g) {
                    return Math.max(-1, Math.min(1, g / 2)) * size / 2;
                }

                anchors.centerIn: parent
                width: size
                height: size

                Repeater {
                    model: 2

                    Rectangle {
                        required property int index

                        anchors.centerIn: parent
                        width: circle.size / (index + 1)
                        height: width
                        radius: width / 2
                        color: "transparent"
                        border.width: 2
                        border.color: page.skin.rail
                    }
                }

                Rectangle {
                    width: 30
                    height: 30
                    radius: 15
                    color: page.skin.accent
                    x: circle.size / 2 - 15 + circle.within(page.car.lateral ?? 0)
                    y: circle.size / 2 - 15 + circle.within(page.car.forward ?? 0)
                }

                Text {
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: page.car.lateral === undefined ? "No g-force data"
                        : Math.hypot(page.car.lateral, page.car.forward).toFixed(2) + " g"
                    color: page.skin.ink
                    font.family: page.skin.font
                    font.pixelSize: 26 * (look.textScale ?? 1)
                }
            }
        }
    }
}
