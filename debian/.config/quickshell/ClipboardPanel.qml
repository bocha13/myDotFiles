// Clipboard history. Omarchy's panel calls omarchy-clipboard-*; this reads
// cliphist, which `desk cliphist` keeps filled from wl-paste.
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

Item {
    id: root
    property bool open: false
    property var rows: []

    onOpenChanged: if (open) loader.running = true

    Process {
        id: loader
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onTextChanged: {
                root.rows = text.trim().length ? text.trim().split("\n").slice(0, 20) : []
            }
        }
    }

    function paste(line) {
        const id = line.split("\t")[0]
        Quickshell.execDetached(["sh", "-c", "cliphist decode " + id + " | wl-copy"])
        root.open = false
    }

    PanelWindow {
        anchors.top: true
        anchors.right: true
        margins.top: 38
        margins.right: 8
        implicitWidth: 480
        implicitHeight: 360
        visible: root.open
        color: "transparent"
        focusable: true
        exclusiveZone: 0
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "desk-clipboard"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        Rectangle {
            anchors.fill: parent
            color: "#ee1d2021"
            border.color: "#ebdbb2"
            border.width: 2

            Text {
                id: title
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 12
                text: root.rows.length ? "Clipboard" : "No cliphist history"
                color: "#ebdbb2"
                font.pixelSize: 14
                font.family: "JetBrainsMono Nerd Font"
            }

            ListView {
                anchors.top: title.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 8
                clip: true
                model: root.rows
                delegate: Text {
                    required property string modelData
                    width: ListView.view.width
                    height: 28
                    text: modelData
                    color: "#ebdbb2"
                    font.pixelSize: 13
                    font.family: "JetBrainsMono Nerd Font"
                    elide: Text.ElideRight
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.paste(modelData)
                    }
                }
            }
        }
    }
}
