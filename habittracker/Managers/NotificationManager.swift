//
//  NotificationManager.swift
//  habittracker
//
//  Created by Marcus Obweger on 11.08.26.
//

import Foundation
import UserNotifications

extension Notification.Name {
    static let openReviewTab = Notification.Name("openReviewTab")
}

class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    
    private override init() {
        super.init()
    }
    
    func setup() {
        UNUserNotificationCenter.current().delegate = self
    }
    
    func requestPermission(completion: @escaping (Bool) -> Void = { _ in }) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                self.scheduleDailyReviewReminder()
            } else if let error = error {
                print("Error requesting notification permissions: \(error.localizedDescription)")
            }
            
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }
    
    func scheduleDailyReviewReminder() {
        let center = UNUserNotificationCenter.current()
        
        // Remove existing to avoid duplicates
        center.removePendingNotificationRequests(withIdentifiers: ["DailyReviewReminder"])
        
        let content = UNMutableNotificationContent()
        content.title = "Review Your Day"
        content.body = "It's time to review your day and keep your streaks alive!"
        content.sound = .default
        content.badge = 1
        
        var dateComponents = DateComponents()
        // Schedule at the exact review hour (e.g., 6:00 AM)
        dateComponents.hour = AppTheme.reviewHour
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(identifier: "DailyReviewReminder", content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling daily reminder: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - UNUserNotificationCenterDelegate
    
    // Handles when the user taps on the notification
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        if response.notification.request.identifier == "DailyReviewReminder" {
            // Broadcast event on the main thread
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: .openReviewTab, object: nil)
            }
        }
        completionHandler()
    }
    
    // Shows the notification even if the app is currently in the foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}
