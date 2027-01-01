import QtQuick

// A small label over a value.
Column {
    id: readout

    required property var theme
    property string label: ""
    property string value: ""
    property color tone: theme.ink
    property int size: 34

    Text {
        text: readout.label.toUpperCase()
        color: readout.theme.dim
        font.family: readout.theme.font
        font.pixelSize: 18 * (look.textScale ?? 1)
        font.letterSpacing: 2
    }

    Text {
        width: readout.width
        textFormat: Text.PlainText // the game wrote this
        elide: Text.ElideRight
        text: readout.value || "—"
        color: readout.tone
        font.family: readout.theme.font
        font.pixelSize: readout.size * (look.textScale ?? 1)
        font.weight: Font.DemiBold
    }
}
