import "qrc:/qml/kit" as Kit

// The plugin's own looks, whatever the dashboard's is. The choice is saved.
Kit.Skin {
    property var plugin
    readonly property var looks: [
        { name: "Track", background: "#07090b", ink: "#f2f6f7", accent: "#2fe0c2" },
        { name: "Amber", background: "#0d0904", ink: "#fff3df", accent: "#ffb020" },
        { name: "Blue", background: "#050a12", ink: "#e6f4ff", accent: "#4fa8ff" },
        { name: "White", background: "#0a0a0b", ink: "#ffffff", accent: "#e9e9ee" }
    ]
    readonly property int chosen: (plugin?.settings.look ?? 0) % looks.length

    background: looks[chosen].background
    ink: looks[chosen].ink
    accent: looks[chosen].accent
    card: Qt.alpha(accent, 0.06)
    corner: 10

    function next() {
        plugin.save("look", (chosen + 1) % looks.length);
    }
}
