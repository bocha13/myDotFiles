import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland
import QtQuick

Item {
    id: root
    property var current: null

    NotificationServer {
        id: server
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        keepOnReload: true

        onNotification: notification => {
            notification.tracked = true
            root.current = notification
            hide.restart()
        }
    }

    Timer {
        id: hide
        interval: 5000
        onTriggered: {
            if (root.current)
                root.current.dismiss()
            root.current = null
        }
    }

    PanelWindow {
        anchors.top: true
        anchors.right: true
        margins.top: 38
        margins.right: 8
        implicitWidth: 420
        implicitHeight: root.current ? 96 : 0
        visible: root.current !== null
        color: "transparent"
        exclusiveZone: 0
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "desk-notifications"

        Rectangle {
            anchors.fill: parent
            color: "#ee1d2021"
            border.color: "#a89984"
            border.width: 2
            visible: root.current !== null

            Column {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 6
                Text {
                    text: root.current ? root.current.summary : ""
                    color: "#ebdbb2"
                    font.pixelSize: 14
                    font.bold: true
                    font.family: "JetBrainsMono Nerd Font"
                    width: parent.width
                    elide: Text.ElideRight
                }
                Text {
                    text: root.current ? root.current.body : ""
                    color: "#d4be98"
                    font.pixelSize: 13
                    font.family: "JetBrainsMono Nerd Font"
                    width: parent.width
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (root.current)
                        root.current.dismiss()
                    root.current = null
                }
            }
        }
    }
}
