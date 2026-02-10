//
//  SettingsStore.swift
//  pomodoro
//
//  Created by Dmytro Deinershtein on 10.02.2026.
//

import Foundation
import Combine

final class SettingsStore: ObservableObject {
    @Published var settings: PomodoroSettings {
        didSet { save() }
    }

    private let key = "pomodoro.settings.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(PomodoroSettings.self, from: data) {
            self.settings = decoded
        } else {
            self.settings = PomodoroSettings()
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
