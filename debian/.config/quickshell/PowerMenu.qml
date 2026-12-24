import Quickshell
import Quickshell.Wayland
import QtQuick

Item {
    id: root
    property bool open: false

    function run(command) {
        Quickshell.execDetached(command)
        root.open = false
    }

    PanelWindow {
        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true
        visible: root.open
        color: "#b31d2021"
        focusable: true
        exclusiveZone: 0
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "desk-power"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Row {
            anchors.centerIn: parent
            spacing: 16

            Repeater {
                model: [
                    { label: "Lock", action: "lock" },
                    { label: "Logout", action: "logout" },
                    { label: "Suspend", action: "suspend" },
                    { label: "Reboot", action: "reboot" },
                    { label: "Shutdown", action: "shutdown" }
                ]
                Rectangle {
                    required property var modelData
                    width: 140
                    height: 80
                    color: "#e6282828"
                    border.color: "#a89984"
                    border.width: 2
                    Text {
                        anchors.centerIn: parent
                        text: modelData.label
                        color: "#ebdbb2"
                        font.pixelSize: 16
                        font.family: "JetBrainsMono Nerd Font"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            const action = modelData.action
                            if (action === "lock") {
                                root.open = false
                                Quickshell.execDetached(["desk", "lock"])
                            } else if (action === "logout") {
                                root.run(["hyprctl", "dispatch", "exit"])
                            } else if (action === "suspend") {
                                root.run(["systemctl", "suspend"])
                            } else if (action === "reboot") {
                                root.run(["systemctl", "reboot"])
                            } else if (action === "shutdown") {
                                root.run(["systemctl", "poweroff"])
                            }
                        }
                    }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            z: -1
            onClicked: root.open = false
        }
    }
}
