//
//  ContentView.swift
//  pomodoro
//
//  Created by Dmytro Deinershtein on 10.02.2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var settingsStore = SettingsStore()
    @StateObject private var vm: PomodoroViewModel

    init() {
        let store = SettingsStore()
        _settingsStore = StateObject(wrappedValue: store)
        _vm = StateObject(wrappedValue: PomodoroViewModel(settingsStore: store))
    }

    var body: some View {
        VStack(spacing: 16) {
            Text(vm.phase.title)
                .font(.title.bold())

            Text(formatTime(vm.secondsLeft))
                .font(.system(size: 56, weight: .semibold, design: .rounded))
                .monospacedDigit()

            HStack(spacing: 12) {
                Button(vm.isRunning ? "Pause" : "Start") {
                    vm.isRunning ? vm.pause() : vm.start()
                }
                .buttonStyle(.borderedProminent)

                Button("Reset") { vm.reset() }
                    .buttonStyle(.bordered)

                Button("Skip") { vm.skip() }
                    .buttonStyle(.bordered)
            }

            Picker("Phase", selection: Binding(
                get: { vm.phase },
                set: { vm.setPhase($0) }
            )) {
                Text("Focus").tag(PomodoroPhase.focus)
                Text("Short").tag(PomodoroPhase.shortBreak)
                Text("Long").tag(PomodoroPhase.longBreak)
            }
            .pickerStyle(.segmented)

            Text("Completed: \(vm.completedPomodoros)")
                .foregroundStyle(.secondary)

            Divider().padding(.vertical, 8)

            SettingsView(settings: $settingsStore.settings)
        }
        .padding()
    }

    private func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}

struct SettingsView: View {
    @Binding var settings: PomodoroSettings

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Settings").font(.headline)

            Stepper("Focus: \(settings.focusMinutes) min", value: $settings.focusMinutes, in: 1...180)
            Stepper("Short break: \(settings.shortBreakMinutes) min", value: $settings.shortBreakMinutes, in: 1...60)
            Stepper("Long break: \(settings.longBreakMinutes) min", value: $settings.longBreakMinutes, in: 1...120)
            Stepper("Long break every: \(settings.longBreakEvery)", value: $settings.longBreakEvery, in: 1...10)

            Toggle("Auto-start breaks", isOn: $settings.autoStartBreaks)
            Toggle("Auto-start pomodoros", isOn: $settings.autoStartPomodoros)
        }
    }
}

