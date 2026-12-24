// Top bar matching ~/.config/omarchy/shell.json:
// left: menu, workspaces
// center: clock (dddd HH:mm, click for the long date), weather just to its right
// right: tray, bluetooth, network, audio, power
// dock off. Font size 14. Glassy background.
import Quickshell
import Quickshell.Hyprland
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bar
        required property var modelData
        screen: modelData

        property bool longDate: false
        property string netName: "offline"
        property string weather: ""

        anchors {
            top: true
            left: true
            right: true
        }
        implicitHeight: 30
        color: "transparent"
        exclusiveZone: 30
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "desk-bar"

        Rectangle {
            anchors.fill: parent
            color: "#b81d2021"
            border.color: "#47ebdbb2"
            border.width: 0
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            spacing: 8

            Text {
                text: "menu"
                color: "#ebdbb2"
                font.pixelSize: 14
                font.family: "JetBrainsMono Nerd Font"
                MouseArea {
                    anchors.fill: parent
                    onClicked: Quickshell.execDetached(["desk", "launcher"])
                }
            }

            Row {
                spacing: 2
                Repeater {
                    model: 10
                    Rectangle {
                        required property int index
                        readonly property bool active: Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === index + 1
                        width: 22
                        height: 22
                        color: active ? "#7daea3" : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: parent.index + 1
                            color: parent.active ? "#1d2021" : "#928374"
                            font.pixelSize: 14
                            font.family: "JetBrainsMono Nerd Font"
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: Hyprland.dispatch("workspace " + (parent.index + 1))
                        }
                    }
                }
            }

            Item { Layout.fillWidth: true }

            Item {
                implicitWidth: clockLabel.implicitWidth
                implicitHeight: clockLabel.implicitHeight

                Text {
                    id: clockLabel
                    anchors.centerIn: parent
                    text: Qt.formatDateTime(clock.date, bar.longDate ? "d MMMM 'W'ww yyyy" : "dddd HH:mm")
                    color: "#ebdbb2"
                    font.pixelSize: 14
                    font.family: "JetBrainsMono Nerd Font"
                    MouseArea {
                        anchors.fill: parent
                        onClicked: bar.longDate = !bar.longDate
                    }
                }

                // centerEnd in shell.json: weather hangs off the clock, clock stays centered.
                Text {
                    anchors.left: parent.right
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: bar.weather
                    visible: bar.weather.length > 0
                    color: "#ebdbb2"
                    font.pixelSize: 14
                    font.family: "JetBrainsMono Nerd Font"
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.MiddleButton)
                                weatherProc.running = true
                            else
                                Quickshell.execDetached(["sh", "-c", "notify-send Weather \"$(desk-weather status)\""])
                        }
                    }
                }
            }

            Item { Layout.fillWidth: true }

            Row {
                spacing: 8
                Repeater {
                    model: SystemTray.items
                    Image {
                        required property var modelData
                        source: Quickshell.iconPath(modelData.icon)
                        sourceSize.width: 16
                        sourceSize.height: 16
                        width: 16
                        height: 16
                        MouseArea {
                            anchors.fill: parent
                            onClicked: parent.modelData.activate()
                        }
                    }
                }
            }

            Text {
                text: {
                    const adapter = Bluetooth.defaultAdapter
                    if (!adapter || !adapter.enabled)
                        return "bt off"
                    return "bt"
                }
                color: "#ebdbb2"
                font.pixelSize: 14
                font.family: "JetBrainsMono Nerd Font"
                MouseArea {
                    anchors.fill: parent
                    onClicked: Quickshell.execDetached(["blueman-manager"])
                }
            }

            Text {
                text: bar.netName
                color: bar.netName === "offline" ? "#928374" : "#ebdbb2"
                font.pixelSize: 14
                font.family: "JetBrainsMono Nerd Font"
                MouseArea {
                    anchors.fill: parent
                    onClicked: Quickshell.execDetached(["nm-connection-editor"])
                }
            }

            Text {
                text: {
                    const sink = Pipewire.defaultAudioSink
                    if (!sink || !sink.audio)
                        return "audio"
                    if (sink.audio.muted)
                        return "muted"
                    return Math.round(sink.audio.volume * 100) + "%"
                }
                color: "#ebdbb2"
                font.pixelSize: 14
                font.family: "JetBrainsMono Nerd Font"
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton)
                            Quickshell.execDetached(["pavucontrol"])
                        else
                            Quickshell.execDetached(["desk", "volume", "mute"])
                    }
                    onWheel: wheel => Quickshell.execDetached(["desk", "volume", wheel.angleDelta.y > 0 ? "up" : "down"])
                }
            }

            Text {
                text: "power"
                color: "#ebdbb2"
                font.pixelSize: 14
                font.family: "JetBrainsMono Nerd Font"
                MouseArea {
                    anchors.fill: parent
                    onClicked: Quickshell.execDetached(["desk", "powermenu"])
                }
            }
        }

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }

        Process {
            id: netProc
            command: ["nmcli", "-t", "-f", "NAME", "connection", "show", "--active"]
            running: true
            stdout: StdioCollector {
                onTextChanged: {
                    const line = text.trim().split("\n")[0]
                    bar.netName = line && line.length ? line : "offline"
                }
            }
        }

        Timer {
            interval: 5000
            running: true
            repeat: true
            onTriggered: netProc.running = true
        }

        Process {
            id: weatherProc
            command: ["desk-weather", "bar"]
            running: true
            stdout: StdioCollector {
                onTextChanged: bar.weather = text.trim()
            }
        }

        Timer {
            interval: 900000
            running: true
            repeat: true
            onTriggered: weatherProc.running = true
        }
    }
}
