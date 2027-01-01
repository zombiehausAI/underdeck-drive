import QtQuick
import "qrc:/qml/kit" as Kit

Shell {
    id: page

    readonly property real revs: (car.rpm ?? 0) / (car.maxRpm || 8000)

    ShiftLights {
        id: shift

        width: parent.width
        height: 44
        theme: page.skin
        level: page.revs
    }

    Item {
        y: shift.height + 12
        width: parent.width
        height: parent.height - y

        Panels {
            id: panels

            wide: page.wide
            count: 3

            Kit.Frame {
                width: panels.cellWidth
                height: panels.cellHeight
                theme: page.skin

                Kit.Gauge {
                    anchors.fill: parent
                    theme: page.skin
                    label: "Engine"
                    unit: "rpm"
                    to: Math.max(1000, Math.ceil((page.car.maxRpm || 8000) / 1000) * 1000)
                    value: page.car.rpm ?? 0
                    dangerAt: (page.car.maxRpm || 8000) * 0.93
                }
            }

            Kit.Frame {
                width: panels.cellWidth
                height: panels.cellHeight
                theme: page.skin

                Column {
                    anchors.centerIn: parent

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: page.car.gear ?? "—"
                        color: page.revs >= 0.93 ? page.skin.danger : page.skin.accent
                        font.family: page.skin.font
                        font.pixelSize: Math.min(260, panels.cellHeight * 0.48)
                        font.weight: Font.Black
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Math.round(page.speed(page.car.speed))
                        color: page.skin.ink
                        font.family: page.skin.font
                        font.pixelSize: Math.min(130, panels.cellHeight * 0.22)
                        font.weight: Font.Bold
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: page.imperial ? "mph" : "km/h"
                        color: page.skin.dim
                        font.family: page.skin.font
                        font.pixelSize: 24 * (look.textScale ?? 1)
                    }
                }
            }

            Kit.Frame {
                width: panels.cellWidth
                height: panels.cellHeight
                theme: page.skin
                title: "Car"

                Column {
                    width: parent.width
                    spacing: 10

                    Kit.SegmentBar {
                        width: parent.width
                        theme: page.skin
                        label: "Throttle"
                        value: page.car.throttle ?? 0
                    }

                    Kit.SegmentBar {
                        width: parent.width
                        theme: page.skin
                        tone: page.skin.danger
                        label: "Brake"
                        value: page.car.brake ?? 0
                    }

                    Kit.SegmentBar {
                        width: parent.width
                        theme: page.skin
                        label: "Fuel"
                        value: page.car.fuel ?? 0
                        warnBelow: page.car.fuel === undefined ? -1 : 0.1
                    }

                    Row {
                        width: parent.width

                        Readout {
                            width: parent.width / 2
                            theme: page.skin
                            size: 32
                            label: "Boost"
                            value: page.car.boost === undefined ? "" : (page.imperial
                                ? (page.car.boost * 14.5038).toFixed(1) + " psi" : page.car.boost.toFixed(2) + " bar")
                        }

                        Readout {
                            width: parent.width / 2
                            theme: page.skin
                            size: 32
                            label: page.car.water === undefined ? "Power" : "Water"
                            value: page.car.water !== undefined ? page.degrees(page.car.water)
                                : page.car.power === undefined ? "" : Math.round(page.car.power / (page.imperial ? 745.7 : 1000))
                                    + (page.imperial ? " hp" : " kW")
                        }
                    }
                }
            }
        }
    }
}
