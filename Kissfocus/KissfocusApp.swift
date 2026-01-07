//
//  KissfocusApp.swift
//  Kissfocus
//
//  Created by TigerSecurity on 2026/1/7.
//

import SwiftUI
import UserNotifications

@main
struct KissfocusApp: App {
    private let notificationDelegate = KissfocusNotificationDelegate()

    init() {
        UNUserNotificationCenter.current().delegate = notificationDelegate
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

final class KissfocusNotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    // Show local notifications even when the app is in the foreground.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        return [.banner, .list, .sound, .badge]
    }
}
