import QtQuick
import "qrc:/qml/kit" as Kit

// What every page stands in: the way out, the tabs, the user's widgets and the alarms.
Item {
    id: shell

    property var plugin
    property var theme // the user's look; this plugin uses its own, below
    readonly property bool ownExit: true
    readonly property bool ownAlerts: true
    readonly property DriveSkin skin: DriveSkin { plugin: shell.plugin }
    readonly property bool wide: width >= height
    readonly property var link: plugin?.values.link ?? ({ ok: true, port: 9999, text: "" })
    readonly property var car: plugin?.values.car ?? ({})
    readonly property bool heard: car.source !== undefined
    readonly property bool imperial: plugin?.settings.imperial === true
    default property alias content: area.data

    function speed(metres) {
        return (metres ?? 0) * (imperial ? 2.23694 : 3.6);
    }

    function degrees(celsius) {
        return celsius === undefined ? "" : Math.round(imperial ? celsius * 1.8 + 32 : celsius) + (imperial ? " °F" : " °C");
    }

    Rectangle {
        anchors.fill: parent
        color: shell.skin.background
    }

    Kit.ExitButton {
        id: exit

        x: 16
        y: 12
        theme: shell.skin
    }

    Flickable {
        anchors.left: exit.right
        anchors.right: units.left
        anchors.margins: 20
        y: 12
        height: 72
        contentWidth: tabs.width
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Kit.PageTabs {
            id: tabs

            theme: shell.skin
            plugin: shell.plugin
        }
    }

    Kit.PadButton {
        id: look_

        anchors.right: parent.right
        anchors.rightMargin: 16
        y: 12
        implicitWidth: 150
        implicitHeight: 72
        theme: shell.skin
        label: shell.skin.looks[shell.skin.chosen].name
        onTapped: shell.skin.next()
    }

    Kit.PadButton {
        id: units

        anchors.right: look_.left
        anchors.rightMargin: 12
        y: 12
        implicitWidth: 130
        implicitHeight: 72
        theme: shell.skin
        label: shell.imperial ? "mph" : "km/h"
        onTapped: shell.plugin.save("imperial", !shell.imperial)
    }

    Kit.WidgetTray {
        id: tray

        theme: shell.skin
        plugin: shell.plugin
        visible: shell.plugin?.widgets.length > 0
        width: shell.wide ? (visible ? 500 : 0) : shell.width - 32
        height: shell.wide ? shell.height - 112 : (visible ? 420 : 0)
        x: shell.wide ? shell.width - (visible ? width + 16 : 0) : 16
        y: shell.height - height - (visible ? 16 : 0)
    }

    Item {
        id: area

        x: 16
        y: 100
        width: (shell.wide ? tray.x : shell.width) - 32
        height: (shell.wide ? shell.height : tray.y) - y - 16
        visible: shell.heard
    }

    Text {
        anchors.fill: area
        visible: !shell.heard
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
        text: !shell.link.ok ? shell.link.text : "Waiting for a game on UDP port " + shell.link.port + ".\n\n"
            + "Forza: Settings › HUD and Gameplay › Data Out on, IP 127.0.0.1, port " + shell.link.port + ".\n"
            + "BeamNG: Options › Other › Protocols › OutGauge on, IP 127.0.0.1, port " + shell.link.port + "."
        color: shell.skin.ink
        font.family: shell.skin.font
        font.pixelSize: 30 * (look.textScale ?? 1)
    }

    // Over the tabs, and after everything so that it is on top.
    AlertChips {
        x: exit.x + exit.width + 20
        y: 12
        width: shell.width - x - 16
        theme: shell.skin
    }
}
