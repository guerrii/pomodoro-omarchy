function command(icon, nextPhase) {
  const message = nextPhase === "break" ? "Focus complete. Time for a break."
                                       : "Break over. Ready to focus?"
  return ["omarchy-notification-send", "--app-name", "Pomodoro",
          "-u", "normal", "-g", icon, "Pomodoro", message]
}
