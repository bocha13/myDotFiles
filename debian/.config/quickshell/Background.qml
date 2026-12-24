import Quickshell
import Quickshell.Wayland
import QtQuick

Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        exclusiveZone: 0
        color: "#1d2021"
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "desk-background"

        Image {
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            source: "file://" + Quickshell.env("HOME") + "/.local/share/backgrounds/1-grubox.jpg"
            asynchronous: true
        }
    }
}
