// Quickshell session for Debian. Same role as Omarchy's shell:
// bar, wallpaper, lock, notifications, OSD, launcher, power menu.
// Omarchy's plugin host is not used. `qs ipc call desk <fn>` is the
// script side, same idea as `omarchy-shell`.
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

ShellRoot {
    id: root

    Background {}
    Bar {}
    Lock { id: lock }
    Osd { id: osd }
    Notifications {}
    Launcher { id: launcher }
    PowerMenu { id: power }
    ClipboardPanel { id: clipboard }

    // Omarchy idle: screensaver at 150s, lock at 300s.
    IdleMonitor {
        id: blank
        timeout: 150
        onIsIdleChanged: Quickshell.execDetached(["hyprctl", "dispatch", "dpms", isIdle ? "off" : "on"])
    }
    IdleMonitor {
        timeout: 300
        onIsIdleChanged: if (isIdle) lock.locked = true
    }

    IpcHandler {
        target: "desk"

        function lock() { lock.locked = true }
        function launcher() { launcher.open = !launcher.open }
        function powermenu() { power.open = !power.open }
        function clipboard() { clipboard.open = !clipboard.open }
        function volumeUp() { osd.adjustVolume(0.05) }
        function volumeDown() { osd.adjustVolume(-0.05) }
        function volumeUpPrecise() { osd.adjustVolume(0.01) }
        function volumeDownPrecise() { osd.adjustVolume(-0.01) }
        function volumeMute() { osd.toggleMute() }
        function brightnessUp() { osd.adjustBrightness("5%+") }
        function brightnessDown() { osd.adjustBrightness("5%-") }
        function brightnessUpPrecise() { osd.adjustBrightness("1%+") }
        function brightnessDownPrecise() { osd.adjustBrightness("1%-") }
    }
}
