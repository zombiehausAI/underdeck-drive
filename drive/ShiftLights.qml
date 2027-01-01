import QtQuick

// Lights that fill towards the redline and flash at it.
Row {
    id: lights

    required property var theme
    property real level: 0 // revs over the redline, 0 to 1
    readonly property bool flash: level >= 0.95
    readonly property int count: 20
    property bool lit: true

    spacing: 6

    Timer {
        interval: 80
        running: lights.flash
        repeat: true
        onTriggered: lights.lit = !lights.lit
        onRunningChanged: lights.lit = true
    }

    Repeater {
        model: lights.count

        Rectangle {
            required property int index
            // Nothing below half the revs, then left to right.
            readonly property bool on: (lights.level - 0.5) / 0.45 * lights.count > index

            width: (lights.width - 6 * (lights.count - 1)) / lights.count
            height: lights.height
            radius: 4
            color: !on || !lights.lit ? lights.theme.rail : index >= 16 ? lights.theme.danger
                : index >= 12 ? lights.theme.warning : lights.theme.accent
        }
    }
}
