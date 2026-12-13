import QtQuick

QtObject {
  required property Item widget

  // Find the native Indicators widget in this section of this screen.
  // Slots can change parents when the user rearranges the bar.
  readonly property Item group: {
    for (let slot = widget.parent; slot; slot = slot.parent) {
      if (!("widgetKey" in slot) || !("activeItem" in slot) || slot.activeItem !== widget)
        continue
      if (!slot.parent) return null
      const siblings = slot.parent.children
      for (let i = 0; i < siblings.length; ++i) {
        const sibling = siblings[i]
        if (sibling.moduleName !== "omarchy.indicators") continue
        const host = sibling.activeItem
        if (host && "revealInactiveIndicators" in host && typeof host.setIndicatorItemHovered === "function")
          return host
      }
      break
    }
    return null
  }

  // Keep the button accessible if moved to a section without Indicators.
  readonly property bool revealed: !group || group.revealInactiveIndicators
}
