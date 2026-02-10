//
//  NotificationService.swift
//  pomodoro
//
//  Created by Dmytro Deinershtein on 10.02.2026.
//

import Foundation
import UserNotifications

final class NotificationService {
    func requestPermission() async {
        let center = UNUserNotificationCenter.current()
        _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    func scheduleTimerDone(after seconds: Int, title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(max(1, seconds)), repeats: false)
        let request = UNNotificationRequest(identifier: "pomodoro.timer.done", content: content, trigger: trigger)

        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["pomodoro.timer.done"])
        UNUserNotificationCenter.current().add(request)
    }

    func cancelTimerDone() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["pomodoro.timer.done"])
    }
}
