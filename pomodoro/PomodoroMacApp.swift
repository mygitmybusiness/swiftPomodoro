//
//  PomodoroMacApp.swift
//  pomodoro
//
//  Created by Dmytro Deinershtein on 10.02.2026.
//

import SwiftUI

@main
struct PomodoroMacApp: App {
    @StateObject private var settingsStore = SettingsStore()
    @StateObject private var vm: PomodoroViewModel

    init() {
        let store = SettingsStore()
        _settingsStore = StateObject(wrappedValue: store)
        _vm = StateObject(wrappedValue: PomodoroViewModel(settingsStore: store))
    }

    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
                .environmentObject(vm)
                .environmentObject(settingsStore)
                .frame(width: 320, height: 520)
        } label: {
            Text(timeString).monospacedDigit()
        }
    }

    private var timeString: String {
        let s = vm.secondsLeft
        return String(format: "%02d:%02d", s/60, s%60)
    }
}
