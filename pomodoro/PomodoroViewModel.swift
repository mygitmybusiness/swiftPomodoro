//
//  PomodoroViewModel.swift
//  pomodoro
//
//  Created by Dmytro Deinershtein on 10.02.2026.
//

import Foundation
import Combine

enum PomodoroPhase: String {
    case focus
    case shortBreak
    case longBreak

    var title: String {
        switch self {
        case .focus: return "Focus"
        case .shortBreak: return "Short break"
        case .longBreak: return "Long break"
        }
    }
}

@MainActor
final class PomodoroViewModel: ObservableObject {
    @Published private(set) var phase: PomodoroPhase = .focus
    @Published private(set) var isRunning: Bool = false
    @Published private(set) var secondsLeft: Int = 25 * 60
    @Published private(set) var completedPomodoros: Int = 0

    private var timerCancellable: AnyCancellable?
    private let settingsStore: SettingsStore
    private let notifications = NotificationService()

    init(settingsStore: SettingsStore) {
        self.settingsStore = settingsStore
        applySettingsForCurrentPhase()
        Task { await notifications.requestPermission() }
    }

    var totalSecondsForPhase: Int {
        let s = settingsStore.settings
        switch phase {
        case .focus: return max(1, s.focusMinutes) * 60
        case .shortBreak: return max(1, s.shortBreakMinutes) * 60
        case .longBreak: return max(1, s.longBreakMinutes) * 60
        }
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        notifications.scheduleTimerDone(
            after: secondsLeft,
            title: "Pomodoro",
            body: "\(phase.title) finished"
        )

        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    func pause() {
        guard isRunning else { return }
        isRunning = false
        timerCancellable?.cancel()
        timerCancellable = nil
        notifications.cancelTimerDone()
    }

    func reset() {
        pause()
        applySettingsForCurrentPhase()
    }

    func skip() {
        pause()
        advancePhase()
    }

    func setPhase(_ newPhase: PomodoroPhase) {
        pause()
        phase = newPhase
        applySettingsForCurrentPhase()
    }

    private func tick() {
        guard secondsLeft > 0 else {
            pause()
            handleFinished()
            return
        }
        secondsLeft -= 1
        if secondsLeft == 0 {
            pause()
            handleFinished()
        }
    }

    private func handleFinished() {
        if phase == .focus {
            completedPomodoros += 1
        }
        advancePhase()
    }

    private func advancePhase() {
        let s = settingsStore.settings

        switch phase {
        case .focus:
            if completedPomodoros > 0, completedPomodoros % max(1, s.longBreakEvery) == 0 {
                phase = .longBreak
            } else {
                phase = .shortBreak
            }
        case .shortBreak, .longBreak:
            phase = .focus
        }

        applySettingsForCurrentPhase()

        if (phase == .focus && s.autoStartPomodoros) || (phase != .focus && s.autoStartBreaks) {
            start()
        }
    }

    private func applySettingsForCurrentPhase() {
        secondsLeft = totalSecondsForPhase
    }
}
