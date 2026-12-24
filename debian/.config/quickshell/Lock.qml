// Session lock. Omarchy's bocha13.lock is a plugin of its shell host and
// cannot load here. This is the same job: wallpaper, clock, password, PAM.
// PAM service is desk-lock (debian/etc/pam.d/desk-lock).
import Quickshell
import Quickshell.Services.Pam
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls

Item {
    id: root
    property bool locked: false

    WlSessionLock {
        id: sessionLock
        locked: root.locked
        surface: lockSurface

        Component {
            id: lockSurface
            WlSessionLockSurface {
                color: "#1d2021"

                Image {
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    source: "file://" + Quickshell.env("HOME") + "/.local/share/backgrounds/1-grubox.jpg"
                    asynchronous: true
                }

                Rectangle {
                    anchors.fill: parent
                    color: "#661d2021"
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 28
                    width: 720

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy")
                        color: "#ebdbb2"
                        font.pixelSize: 32
                        font.family: "JetBrainsMono Nerd Font"
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        color: "#ebdbb2"
                        font.pixelSize: 96
                        font.family: "JetBrainsMono Nerd Font"
                    }

                    TextField {
                        id: password
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 720
                        height: 72
                        placeholderText: root.failed > 0 ? "Wrong password (" + root.failed + ")" : "Enter password…"
                        echoMode: TextInput.Password
                        font.pixelSize: 20
                        font.family: "JetBrainsMono Nerd Font"
                        color: "#ebdbb2"
                        placeholderTextColor: "#928374"
                        background: Rectangle {
                            color: "#7a32302f"
                            border.color: root.failed > 0 ? "#ea6962" : "#ebdbb2"
                            border.width: 4
                            radius: 8
                        }
                        onAccepted: {
                            pam.respond(text)
                            text = ""
                        }
                        Component.onCompleted: forceActiveFocus()
                    }
                }

                SystemClock {
                    id: clock
                    precision: SystemClock.Minutes
                }
            }
        }
    }

    property int failed: 0

    PamContext {
        id: pam
        config: "desk-lock"

        onCompleted: result => {
            if (result === PamResult.Success) {
                root.failed = 0
                root.locked = false
            } else {
                root.failed += 1
            }
        }
    }

    onLockedChanged: {
        if (locked) {
            failed = 0
            pam.start()
        } else {
            pam.abort()
            Quickshell.execDetached(["hyprctl", "dispatch", "dpms", "on"])
        }
    }
}
