import Quickshell
import Quickshell.Wayland
import QtQuick

Item {
    id: root
    property bool open: false

    PanelWindow {
        id: win
        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true
        visible: root.open
        color: "#801d2021"
        focusable: true
        exclusiveZone: 0
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "desk-launcher"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Rectangle {
            anchors.centerIn: parent
            width: 640
            height: 420
            color: "#eb282828"
            border.color: "#ebdbb2"
            border.width: 2

            TextInput {
                id: query
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 12
                height: 36
                color: "#ebdbb2"
                font.pixelSize: 16
                font.family: "JetBrainsMono Nerd Font"
                clip: true
                selectByMouse: true
                onTextChanged: list.currentIndex = 0
                Keys.onEscapePressed: root.open = false
                Keys.onReturnPressed: list.activateCurrent()
                Keys.onDownPressed: list.currentIndex = Math.min(list.count - 1, list.currentIndex + 1)
                Keys.onUpPressed: list.currentIndex = Math.max(0, list.currentIndex - 1)
            }

            ListView {
                id: list
                anchors.top: query.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 8
                clip: true
                model: DesktopEntries.applications
                currentIndex: 0

                function matches(entry) {
                    if (!entry || entry.noDisplay)
                        return false
                    if (!query.text.length)
                        return true
                    return entry.name.toLowerCase().indexOf(query.text.toLowerCase()) >= 0
                }

                function activateCurrent() {
                    const entry = currentItem && currentItem.entry
                    if (!entry)
                        return
                    entry.execute()
                    query.text = ""
                    root.open = false
                }

                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    property var entry: modelData
                    width: ListView.view.width
                    height: list.matches(modelData) ? 32 : 0
                    visible: height > 0
                    color: ListView.isCurrentItem ? "#7daea3" : "transparent"
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        text: modelData.name
                        color: parent.ListView.isCurrentItem ? "#1d2021" : "#ebdbb2"
                        font.pixelSize: 14
                        font.family: "JetBrainsMono Nerd Font"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            modelData.execute()
                            query.text = ""
                            root.open = false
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

        onVisibleChanged: if (visible) query.forceActiveFocus()
    }
}
