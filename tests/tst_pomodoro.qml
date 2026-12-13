import QtQuick
import QtTest
import "../timer/core"
import "../timer/core/Notification.js" as Notification

TestCase {
  name: "Pomodoro"
  Pomodoro { id: timer }
  SignalSpy { id: notifications; target: timer; signalName: "finished" }

  function init() {
    timer.reset()
    timer.settings = {}
    timer.customWork = 1
    timer.customBreak = 5
    notifications.clear()
  }

  function test_idle() {
    compare(timer.seconds, 1500)
    compare(timer.fractionLeft, 1)
    verify(timer.idle)
    verify(!timer.ticker.running)
    timer.skip()
    compare(timer.cycle, 1)
    verify(!timer.onBreak)
  }

  function test_icons_follow_focus_and_break() {
    const emptyTomato = "\uE002"
    const tickingTomato = "\uE003"
    const pause = "\u{F03E4}"
    const palm = "\uE006"

    compare(timer.icon, emptyTomato)
    timer.selectPair(45, 15)
    compare(timer.icon, emptyTomato)
    timer.toggle(100)
    compare(timer.icon, tickingTomato)
    timer.toggle(200)
    compare(timer.icon, pause)
    timer.toggle(300)
    compare(timer.icon, tickingTomato)

    timer.update(timer.deadline)
    verify(!timer.running)
    compare(timer.icon, palm)
    timer.toggle(500)
    compare(timer.icon, palm)
    timer.toggle(600)
    compare(timer.icon, pause)
    timer.toggle(700)
    compare(timer.icon, palm)

    timer.update(timer.deadline)
    compare(timer.cycle, 2)
    compare(timer.icon, emptyTomato)
    timer.toggle(900)
    compare(timer.icon, tickingTomato)
    timer.skip()
    compare(timer.icon, palm)
    timer.reset()
    compare(timer.icon, emptyTomato)
  }

  function test_presets() {
    const pairs = [[25, 5], [50, 10], [45, 15], [20, 5]]
    compare(timer.presets, pairs)
    for (const pair of pairs) {
      timer.selectPair(pair[0], pair[1])
      verify(!timer.running && !timer.paused && !timer.ticker.running)
      compare(timer.seconds, pair[0] * 60)
      timer.toggle(100)
      timer.update(timer.deadline)
      verify(timer.onBreak && !timer.running)
      compare(timer.seconds, pair[1] * 60)
      timer.toggle(200)
      timer.update(timer.deadline)
      verify(!timer.onBreak && !timer.running)
      compare(timer.seconds, pair[0] * 60)
      compare(timer.cycle, 2)
    }
    compare(notifications.count, 8)
  }

  function test_repeating_selected_pair() {
    timer.selectPair(50, 10)
    for (let i = 1; i <= 5; ++i) {
      compare(timer.cycle, i)
      timer.toggle(100)
      timer.update(timer.deadline)
      compare(timer.seconds, 600)
      timer.toggle(200)
      timer.update(timer.deadline)
      compare(timer.seconds, 3000)
      verify(!timer.running)
    }
  }

  function test_pause_and_resume() {
    timer.toggle(1000)
    verify(timer.ticker.running)
    timer.toggle(2450)
    compare(timer.remainingMs, 1498550)
    verify(timer.paused)
    verify(!timer.ticker.running)
    timer.update(9999999)
    compare(timer.seconds, 1499)
    timer.toggle(10000000)
    compare(timer.deadline, 11498550)
    timer.update(timer.deadline - 1)
    compare(timer.seconds, 1)
    timer.update(timer.deadline)
    verify(timer.onBreak)
    compare(timer.seconds, 300)
    compare(notifications.count, 1)
  }

  function test_ring() {
    timer.selectPair(1, 5)
    timer.toggle(0)
    compare(timer.fractionLeft, 1)
    timer.update(15000)
    compare(timer.fractionLeft, 0.75)
    timer.toggle(30000)
    timer.update(70000)
    compare(timer.fractionLeft, 0.5)
    timer.toggle(70000)
    timer.update(100000)
    compare(timer.fractionLeft, 1)
    verify(timer.onBreak)
    timer.toggle(100000)
    timer.update(175000)
    compare(timer.fractionLeft, 0.75)
  }

  function test_switch_pair_stops_countdown() {
    timer.toggle(1)
    const previousDeadline = timer.deadline
    timer.selectPair(50, 10)
    timer.update(previousDeadline)
    compare(timer.seconds, 3000)
    verify(!timer.running && !timer.paused && !timer.ticker.running)
    compare(notifications.count, 0)
  }

  function test_late_tick() {
    timer.toggle(10)
    timer.update(86400000)
    timer.update(86400001)
    compare(notifications.count, 1)
    compare(notifications.signalArguments[0][0], "break")
    verify(!timer.running && timer.onBreak)
    compare(timer.seconds, 300)
    compare(timer.cycle, 1)
  }

  function test_manual_break_and_skip() {
    timer.toggle(100)
    timer.skip()
    verify(!timer.running && timer.onBreak)
    timer.toggle(500)
    timer.skip()
    verify(!timer.running && !timer.onBreak)
    compare(timer.cycle, 2)
    compare(notifications.count, 0)
  }

  function test_pause_at_deadline() {
    timer.toggle(0)
    timer.toggle(timer.deadline)
    verify(!timer.running && timer.onBreak)
    compare(notifications.count, 1)
  }

  function test_custom_pair() {
    timer.adjustCustom(true, -5)
    compare(timer.customWork, 1)
    timer.adjustCustom(false, 200)
    compare(timer.customBreak, 99)
    timer.adjustCustom(true, 5)
    timer.selectPair(timer.customWork, timer.customBreak)
    verify(!timer.running && !timer.paused && !timer.ticker.running)
    timer.toggle(100)
    timer.adjustCustom(true, 1)
    timer.adjustCustom(false, -1)
    compare(timer.seconds, 360)
    timer.skip()
    compare(timer.seconds, 5940)
    timer.reset()
    compare(timer.seconds, 1500)
    compare(timer.cycle, 1)
    verify(!timer.ticker.running)
  }

  function test_settings_and_reset() {
    timer.settings = {focusMinutes: "45", shortMinutes: 8}
    compare(timer.seconds, 2700)
    timer.toggle(0)
    timer.settings = {focusMinutes: 30, shortMinutes: 10}
    compare(timer.seconds, 2700)
    timer.update(timer.deadline)
    compare(timer.seconds, 480)
    timer.reset()
    verify(timer.idle)
    compare(timer.seconds, 1800)
  }

  function test_clock() {
    compare(timer.clock, "25:00")
    timer.selectPair(99, 1)
    timer.toggle(0)
    compare(timer.clock, "99:00")
    timer.update(timer.deadline - 303000)
    compare(timer.clock, "05:03")
    timer.update(timer.deadline - 1)
    compare(timer.clock, "00:01")
    timer.update(timer.deadline)
    compare(timer.clock, "01:00")
  }

  function test_notification_text() {
    timer.toggle(0)
    timer.update(timer.deadline)
    const rest = Notification.command(timer.icon, notifications.signalArguments[0][0])
    compare(rest[0], "omarchy-notification-send")
    compare(rest[rest.length - 1], "Focus complete. Time for a break.")
    timer.toggle(100)
    timer.update(timer.deadline)
    const focus = Notification.command(timer.icon, notifications.signalArguments[1][0])
    compare(focus[focus.length - 1], "Break over. Ready to focus?")
  }

  function test_invalid_settings() {
    for (const value of [0, -5, 1.5, 100, "<img src='x'>", "NaN"]) {
      timer.settings = {focusMinutes: value}
      compare(timer.seconds, 1500)
      timer.selectPair(value, 8)
      compare(timer.selected, null)
      verify(timer.idle)
    }
  }
}
