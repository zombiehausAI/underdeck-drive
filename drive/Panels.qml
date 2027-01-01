import QtQuick

// Panels side by side when the screen lies flat, stacked when it stands. Each child takes
// cellWidth and cellHeight.
Grid {
    id: panels

    property bool wide: true
    property int count: 3

    anchors.fill: parent
    columns: wide ? count : 1
    spacing: 16

    readonly property real cellWidth: (width - spacing * (columns - 1)) / columns
    readonly property real cellHeight: wide ? height : (height - spacing * (count - 1)) / count
}
