import QtQuick
import qs.Commons
import qs.Ui
import "timer"

BarWidget {
  id: root
  moduleName: "guerrii.pomodoro"

  property bool popupOpen: false
  readonly property bool revealed: !bar || !Session.idle || popupOpen || inTraySection
    || setting("alwaysShow", false) === true || indicators.revealed
  implicitWidth: vertical ? barSize : revealed ? button.implicitWidth : 0
  implicitHeight: vertical ? (revealed ? button.implicitHeight : 0) : barSize

  onSettingsChanged: Session.settings = settings
  function close() { popupOpen = false }

  IndicatorReveal { id: indicators; widget: root }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    visible: root.revealed
    concealed: !root.revealed
    maintainIndicatorReveal: true
    revealHost: indicators.group
    slotSize: Style.bar.statusSlot
    text: Session.icon
    tooltipText: root.popupOpen ? "" : "Pomodoro Timer"
    labelText: !root.vertical && (Session.running || Session.paused) ? Session.clock : ""
    dimmed: Session.idle && !tooltipHovered && !root.popupOpen
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.LeftButton || mouseButton === Qt.RightButton)
        root.popupOpen = !root.popupOpen
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    triggerMode: "click"
    open: root.popupOpen
    contentWidth: fittedContentWidth(Style.space(422))
    contentHeight: fittedContentHeight(card.implicitHeight)

    Flickable {
      anchors.fill: parent
      contentWidth: width
      contentHeight: card.implicitHeight
      interactive: contentHeight > height
      boundsBehavior: Flickable.StopAtBounds
      clip: interactive
      PomodoroCard {
        id: card
        width: parent.width
      }
    }
  }
}
