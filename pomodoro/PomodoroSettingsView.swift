import SwiftUI

struct PomodoroSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var settingsStore: SettingsStore
    @EnvironmentObject var vm: PomodoroViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Settings")
                    .font(.headline)
                Spacer()
                Button("Close") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }

            GroupBox("Durations") {
                VStack(alignment: .leading, spacing: 10) {
                    Stepper("Focus: \(settingsStore.settings.focusMinutes) min",
                            value: $settingsStore.settings.focusMinutes,
                            in: 1...180)

                    Stepper("Short break: \(settingsStore.settings.shortBreakMinutes) min",
                            value: $settingsStore.settings.shortBreakMinutes,
                            in: 1...60)

                    Stepper("Long break: \(settingsStore.settings.longBreakMinutes) min",
                            value: $settingsStore.settings.longBreakMinutes,
                            in: 1...120)

                    Stepper("Long break every: \(settingsStore.settings.longBreakEvery)",
                            value: $settingsStore.settings.longBreakEvery,
                            in: 1...10)
                }
                .font(.subheadline)
                .padding(.top, 6)
            }

            GroupBox("Automation") {
                VStack(alignment: .leading, spacing: 10) {
                    Toggle("Auto-start breaks", isOn: $settingsStore.settings.autoStartBreaks)
                    Toggle("Auto-start pomodoros", isOn: $settingsStore.settings.autoStartPomodoros)
                }
                .font(.subheadline)
                .padding(.top, 6)
            }

            Divider()

            HStack {
                Button("Reset current phase") { vm.reset() }
                    .buttonStyle(.bordered)

                Spacer()

                Button("Quit") { NSApplication.shared.terminate(nil) }
                    .buttonStyle(.borderless)
            }
        }
        .padding(14)
        .frame(width: 360)
    }
}
