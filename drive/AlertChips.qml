import QtQuick

// Alarms as chips over the tabs, so that nothing you are flying by is ever covered. A tap puts
// one away.
Flow {
    id: chips

    required property var theme
    readonly property var alerts: pluginScreen.alerts
    readonly property var order: ({ critical: 0, warning: 1, info: 2 })
    // The worst first. Through a string, so chips are rebuilt only when the alarms change.
    readonly property string key: JSON.stringify(alerts.slice().sort((a, b) => order[a.level] - order[b.level]))
    readonly property var sorted: JSON.parse(key)

    spacing: 10

    Repeater {
        model: chips.sorted

        Rectangle {
            id: chip

            required property var modelData
            readonly property color tone: modelData.level === "critical" ? chips.theme.danger
                : modelData.level === "warning" ? chips.theme.warning : chips.theme.accent

            width: Math.min(chips.width, words.implicitWidth + 44)
            height: 72
            radius: 10
            color: chips.theme.background
            border.width: 3
            border.color: tone

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: chip.tone
                opacity: 0.18

                SequentialAnimation on opacity {
                    running: chip.modelData.level === "critical"
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.55; duration: 400 }
                    NumberAnimation { to: 0.18; duration: 400 }
                }
            }

            Text {
                id: words

                anchors.centerIn: parent
                width: Math.min(implicitWidth, chip.width - 24)
                elide: Text.ElideRight
                textFormat: Text.PlainText // a game or another plugin wrote this
                text: chip.modelData.title + (chip.modelData.text && chip.modelData.text.length < 24
                    ? " · " + chip.modelData.text : "")
                color: chips.theme.ink
                font.family: chips.theme.font
                font.pixelSize: 28 * (look.textScale ?? 1)
                font.weight: Font.Bold
            }

            MouseArea {
                anchors.fill: parent
                onClicked: pluginScreen.dismiss(chip.modelData.plugin, chip.modelData.id)
            }
        }
    }
}
