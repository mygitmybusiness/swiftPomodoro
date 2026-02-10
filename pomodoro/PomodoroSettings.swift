//
//  PomodoroSettings.swift
//  pomodoro
//
//  Created by Dmytro Deinershtein on 10.02.2026.
//

import Foundation

struct PomodoroSettings: Codable, Equatable {
    var focusMinutes: Int = 30
    var shortBreakMinutes: Int = 5
    var longBreakMinutes: Int = 15
    var longBreakEvery: Int = 4

    var autoStartBreaks: Bool = false
    var autoStartPomodoros: Bool = false
}
