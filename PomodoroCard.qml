import QtQuick
import QtQuick.Shapes
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "timer"

Column {
  id: card
  property bool custom: false
  readonly property color ink: Commons.Color.popups.text
  readonly property color accent: Session.onBreak ? Commons.Color.splashAccent : Commons.Color.accent
  readonly property int gap: Style.spacing.controlGap
  spacing: Style.space(13)

  component Label: Text {
    textFormat: Text.PlainText
    font.family: Style.font.family
    font.pixelSize: Style.font.body
    color: card.ink
    elide: Text.ElideRight
    fontSizeMode: Text.HorizontalFit
  }

  component Control: Button {
    foreground: card.ink
    accent: card.accent
    horizontalPadding: Style.space(5)
    height: Style.space(34)
    opacity: enabled ? 1 : 0.42
  }

  Row {
    width: parent.width
    spacing: Style.space(20)

    Item {
      id: dial
      width: Math.min(Style.space(158), parent.width * 0.41)
      height: width
      anchors.verticalCenter: parent.verticalCenter
      readonly property real stroke: Style.space(5)
      readonly property real radius: (width - stroke) / 2
      readonly property color hand: Session.paused ? card.ink : card.accent
      LayoutMirroring.enabled: false
      LayoutMirroring.childrenInherit: true

      Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "transparent"
        border.width: dial.stroke
        border.color: Util.alpha(card.ink, 0.13)
        antialiasing: true
      }

      Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
          strokeWidth: dial.stroke
          strokeColor: dial.hand
          fillColor: "transparent"
          capStyle: ShapePath.RoundCap
          PathAngleArc {
            centerX: dial.width / 2
            centerY: dial.height / 2
            radiusX: dial.radius
            radiusY: dial.radius
            startAngle: -90
            sweepAngle: 360 * Session.fractionLeft
          }
        }
      }

      Repeater {
        model: 12
        Item {
          required property int index
          anchors.fill: parent
          rotation: index * 30
          Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: dial.stroke + Style.space(5)
            width: Math.max(1, Style.space(1))
            height: Style.space(index % 3 ? 4 : 7)
            color: Util.alpha(card.ink, index % 3 ? 0.3 : 0.7)
            antialiasing: true
          }
        }
      }

      Column {
        anchors.centerIn: parent
        width: parent.width - Style.space(32)
        spacing: Style.space(1)
        Label {
          anchors.horizontalCenter: parent.horizontalCenter
          font.pixelSize: Style.font.iconLarge
          color: dial.hand
          text: Session.icon
        }
        Label {
          width: parent.width
          horizontalAlignment: Text.AlignHCenter
          font.pixelSize: Style.font.display * 1.4
          font.bold: true
          text: Session.clock
        }
        Label {
          anchors.horizontalCenter: parent.horizontalCenter
          font.pixelSize: Style.font.bodySmall
          text: Session.minutes + " min"
          opacity: 0.8
        }
      }
    }

    Column {
      width: parent.width - dial.width - parent.spacing
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(13)

      Label {
        width: parent.width
        font.pixelSize: Style.font.bodySmall
        font.bold: true
        font.letterSpacing: Style.spaceReal(0.6)
        text: "POMODORO  ·  CYCLE " + Session.cycle
        color: card.accent
      }

      Column {
        width: parent.width
        spacing: Style.space(3)
        Label {
          width: parent.width
          font.bold: true
          font.pixelSize: Style.font.display
          text: Session.paused ? "Paused" : Session.onBreak ? "Break" : "Focus"
        }
        Label {
          width: parent.width
          opacity: 0.78
          text: Session.onBreak ? "Next · " + Session.workMinutes + " min focus"
                                : "Next · " + Session.breakMinutes + " min break"
        }
      }

      Row {
        width: parent.width
        spacing: card.gap
        Control {
          width: parent.width - skip.width - reset.width - 2 * parent.spacing
          background: Util.alpha(card.accent, 0.19)
          foreground: card.accent
          iconText: Session.running ? "󰏤" : "󰐊"
          text: Session.running ? "Pause" : Session.paused ? "Resume" : "Start"
          onClicked: Session.toggle(Date.now())
        }
        Control {
          id: skip
          width: height
          enabled: Session.running || Session.paused || Session.onBreak
          iconText: "󰒭"
          tooltipText: "Skip"
          onClicked: Session.skip()
        }
        Control {
          id: reset
          width: height
          enabled: !Session.idle || Session.selected !== null
          iconText: "󰑓"
          tooltipText: "Reset"
          onClicked: Session.reset()
        }
      }
    }
  }

  PanelSeparator { foreground: card.ink }

  Column {
    width: parent.width
    spacing: Style.space(6)
    Item {
      width: parent.width
      height: edit.height
      Label {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: edit.left
        text: "Work + break (min)"
        font.pixelSize: Style.font.bodySmall
        opacity: 0.8
      }
      Control {
        id: edit
        anchors.right: parent.right
        height: Style.space(26)
        foreground: card.accent
        text: card.custom ? "Presets" : "Custom"
        iconText: card.custom ? "󰕮" : "󰒓"
        fontSize: Style.font.bodySmall
        onClicked: card.custom = !card.custom
      }
    }

    // Both views occupy the same strip so the panel stays anchored while editing.
    Row {
      width: parent.width
      spacing: card.gap
      visible: !card.custom
      Repeater {
        model: Session.presets
        Control {
          required property var modelData
          readonly property bool current: Session.workMinutes === modelData[0] && Session.breakMinutes === modelData[1]
          width: (parent.width - (Session.presets.length - 1) * card.gap) / Session.presets.length
          text: modelData[0] + " + " + modelData[1]
          foreground: current ? card.accent : card.ink
          background: Util.alpha(foreground, current ? 0.16 : 0.055)
          onClicked: Session.selectPair(modelData[0], modelData[1])

          Rectangle {
            visible: parent.current
            anchors.bottom: parent.bottom
            width: parent.width
            height: Style.space(2)
            color: card.accent
          }
        }
      }
    }

    Row {
      id: editor
      visible: card.custom
      width: parent.width
      spacing: card.gap
      Stepper { work: true }
      Stepper { work: false }
      Control {
        id: applyCustom
        width: height
        foreground: card.accent
        background: Util.alpha(card.accent, 0.19)
        iconText: "󰄬"
        tooltipText: "Apply (" + Session.customWork + "m + " + Session.customBreak + "m)"
        onClicked: {
          Session.selectPair(Session.customWork, Session.customBreak)
          card.custom = false
        }
      }
    }
  }

  component Stepper: Rectangle {
    id: stepper
    required property bool work
    readonly property int value: work ? Session.customWork : Session.customBreak
    width: (editor.width - applyCustom.width - 2 * card.gap) / 2
    height: Style.space(34)
    color: Util.alpha(card.ink, 0.055)
    radius: Style.cornerRadius

    Label {
      anchors.left: parent.left
      anchors.leftMargin: Style.space(7)
      anchors.right: adjust.left
      anchors.verticalCenter: parent.verticalCenter
      text: stepper.work ? "Work" : "Break"
      font.pixelSize: Style.font.bodySmall
      fontSizeMode: Text.HorizontalFit
    }
    Row {
      id: adjust
      anchors.right: parent.right
      anchors.rightMargin: Style.space(5)
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(3)
      Control {
        text: "−"
        width: Style.space(24)
        height: width
        enabled: stepper.value > 1
        onClicked: Session.adjustCustom(stepper.work, -1)
        onRightClicked: Session.adjustCustom(stepper.work, -5)
      }
      Label {
        anchors.verticalCenter: parent.verticalCenter
        width: Style.space(23)
        horizontalAlignment: Text.AlignHCenter
        text: stepper.value + "m"
      }
      Control {
        text: "+"
        width: Style.space(24)
        height: width
        enabled: stepper.value < 99
        onClicked: Session.adjustCustom(stepper.work, 1)
        onRightClicked: Session.adjustCustom(stepper.work, 5)
      }
    }
  }
}
