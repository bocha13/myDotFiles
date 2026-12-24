import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import QtQuick

Item {
    id: root
    property bool shown: false
    property string label: ""
    property real amount: 0

    function sink() {
        return Pipewire.defaultAudioSink
    }

    function adjustVolume(delta) {
        const node = sink()
        if (!node || !node.audio)
            return
        node.audio.muted = false
        node.audio.volume = Math.max(0, Math.min(1, node.audio.volume + delta))
        label = "Volume " + Math.round(node.audio.volume * 100) + "%"
        amount = node.audio.volume
        shown = true
        hide.restart()
    }

    function toggleMute() {
        const node = sink()
        if (!node || !node.audio)
            return
        node.audio.muted = !node.audio.muted
        label = node.audio.muted ? "Muted" : "Volume " + Math.round(node.audio.volume * 100) + "%"
        amount = node.audio.muted ? 0 : node.audio.volume
        shown = true
        hide.restart()
    }

    function adjustBrightness(step) {
        bright.command = ["brightnessctl", "set", step]
        bright.running = true
    }

    Process {
        id: bright
        stdout: StdioCollector {
            onTextChanged: {
                const match = text.match(/(\d+)%/)
                const pct = match ? Number(match[1]) : 0
                root.label = "Brightness " + pct + "%"
                root.amount = pct / 100
                root.shown = true
                hide.restart()
            }
        }
    }

    Timer {
        id: hide
        interval: 1600
        onTriggered: root.shown = false
    }

    PanelWindow {
        anchors.bottom: true
        anchors.horizontalCenter: true
        margins.bottom: 48
        implicitWidth: 280
        implicitHeight: 48
        visible: root.shown
        color: "transparent"
        exclusiveZone: 0
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "desk-osd"

        Rectangle {
            anchors.fill: parent
            color: "#e61d2021"
            border.color: "#a89984"
            border.width: 2
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: root.label
                color: "#ebdbb2"
                font.pixelSize: 14
                font.family: "JetBrainsMono Nerd Font"
            }
            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                width: 120
                height: 6
                color: "#3c3836"
                Rectangle {
                    width: parent.width * root.amount
                    height: parent.height
                    color: "#7daea3"
                }
            }
        }
    }
}
