pragma Singleton
import QtQuick
import Quickshell
import "core"
import "core/Notification.js" as Notification

// One countdown and one notification, even with a bar on each monitor.
Pomodoro {
  onFinished: function(nextPhase) {
    Quickshell.execDetached(Notification.command(icon, nextPhase))
  }
}
