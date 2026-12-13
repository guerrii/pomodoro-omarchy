import QtQuick
import QtTest
import ".."

TestCase {
  name: "IndicatorReveal"

  component PluginSlot: Item {
    property string widgetKey: "plugin"
    property Item activeItem: widget
    property alias reveal: reveal
    Item {
      id: widget
      IndicatorReveal { id: reveal; widget: widget }
    }
  }

  Item {
    id: section
    Item {
      id: nativeSlot
      property string moduleName: "omarchy.indicators"
      property Item activeItem: indicators
      Item {
        id: indicators
        property bool revealInactiveIndicators: false
        function setIndicatorItemHovered(hovered, item) { revealInactiveIndicators = hovered }
      }
    }
    PluginSlot { id: first }
    PluginSlot { id: second }
  }
  Item { id: otherSection }

  function cleanup() {
    indicators.revealInactiveIndicators = false
    nativeSlot.activeItem = indicators
    first.parent = section
  }

  function test_shared_visibility() {
    compare(first.reveal.group, indicators)
    compare(second.reveal.group, indicators)
    verify(!first.reveal.revealed && !second.reveal.revealed)
    indicators.revealInactiveIndicators = true
    verify(first.reveal.revealed && second.reveal.revealed)
    indicators.revealInactiveIndicators = false
    verify(!first.reveal.revealed && !second.reveal.revealed)
  }

  function test_move_between_sections() {
    first.parent = otherSection
    compare(first.reveal.group, null)
    verify(first.reveal.revealed)
    verify(!second.reveal.revealed)
    first.parent = section
    compare(first.reveal.group, indicators)
    verify(!first.reveal.revealed)
  }

  function test_group_load_and_reload() {
    nativeSlot.activeItem = null
    verify(first.reveal.revealed && second.reveal.revealed)
    nativeSlot.activeItem = otherSection
    compare(first.reveal.group, null)
    nativeSlot.activeItem = indicators
    verify(!first.reveal.revealed && !second.reveal.revealed)
  }
}
