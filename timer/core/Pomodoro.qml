import QtQuick

QtObject {
  id: root

  readonly property var presets: [[25, 5], [50, 10], [45, 15], [20, 5]]
  property var settings: ({})
  property var selected: null
  property int customWork: 1
  property int customBreak: 5
  property int cycle: 1
  property bool onBreak: false

  readonly property int workMinutes: selected ? selected[0] : validMinutes(settings.focusMinutes, 25)
  readonly property int breakMinutes: selected ? selected[1] : validMinutes(settings.shortMinutes, 5)
  readonly property int minutes: onBreak ? breakMinutes : workMinutes
  readonly property int durationMs: minutes * 60000
  property int remainingMs: 0
  property double deadline: 0
  readonly property bool running: deadline > 0
  readonly property bool paused: !running && remainingMs > 0
  readonly property bool idle: !running && !paused && !onBreak && cycle === 1
  // Nerd Fonts glyphs shared by the bar, dial and phase notifications.
  readonly property string icon: {
    if (paused) return "\u{F03E4}" // md-pause
    if (onBreak) return "\uE006" // pom-long_pause
    return running ? "\uE003" : "\uE002" // pom-pomodoro_ticking / estimated
  }
  readonly property int seconds: Math.ceil((remainingMs || durationMs) / 1000)
  readonly property string clock: String(Math.floor(seconds / 60)).padStart(2, "0")
    + ":" + String(seconds % 60).padStart(2, "0")
  readonly property real fractionLeft: (remainingMs || durationMs) / durationMs
  signal finished(string nextPhase)

  function validMinutes(value, fallback) {
    const n = Number(value)
    return Number.isInteger(n) && n >= 1 && n <= 99 ? n : fallback
  }

  function adjustCustom(work, delta) {
    const value = (work ? customWork : customBreak) + delta
    if (work) customWork = Math.max(1, Math.min(99, value))
    else customBreak = Math.max(1, Math.min(99, value))
  }

  function reset() {
    deadline = 0
    remainingMs = 0
    onBreak = false
    cycle = 1
    selected = null
  }

  function selectPair(work, rest) {
    if (!validMinutes(work, 0) || !validMinutes(rest, 0)) return
    reset()
    selected = [Number(work), Number(rest)]
  }

  function toggle(now) {
    if (running) {
      if (now >= deadline) return update(now)
      remainingMs = Math.min(durationMs, deadline - now)
      deadline = 0
    } else {
      // Keep the chosen durations through the entire cycle, including pauses.
      if (!selected) selected = [workMinutes, breakMinutes]
      if (!remainingMs) remainingMs = durationMs
      deadline = now + remainingMs
    }
  }

  function advance() {
    const wasBreak = onBreak
    deadline = 0
    remainingMs = 0
    onBreak = !wasBreak
    if (wasBreak) cycle++
  }

  function skip() {
    if (running || paused || onBreak) advance()
  }

  function update(now) {
    if (!running) return
    if (now < deadline) {
      remainingMs = Math.min(durationMs, deadline - now)
      return
    }
    // Only the Start button may begin the next phase, even after suspend.
    advance()
    finished(onBreak ? "break" : "focus")
  }

  readonly property Timer ticker: Timer {
    running: root.running
    repeat: true
    interval: 1000
    onTriggered: root.update(Date.now())
  }
}
