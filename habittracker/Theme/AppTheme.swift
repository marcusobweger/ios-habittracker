//
//  AppTheme.swift
//  habittracker
//
//  Created by Marcus Obweger on 31.07.26.
//

import SwiftUI

/// Centralized design tokens for a clean, minimal aesthetic.
enum AppTheme {

    // MARK: - Review

    /// The hour (24h format) at which yesterday's review becomes available.
    static let reviewHour = 6

    /// The latest calendar day that is currently eligible for review based on the 6 AM cutoff.
    static var latestReviewableDate: Date {
        let calendar = Calendar.current
        let now = Date.now
        let today = calendar.startOfDay(for: now)
        let todayReviewTime = calendar.date(
            bySettingHour: reviewHour, minute: 0, second: 0, of: now
        )!

        if now >= todayReviewTime {
            // Past 6 AM today → yesterday is reviewable
            return calendar.date(byAdding: .day, value: -1, to: today)!
        } else {
            // Before 6 AM today → day before yesterday is the latest
            return calendar.date(byAdding: .day, value: -2, to: today)!
        }
    }

    // MARK: - Corner Radii

    static let cardCornerRadius: CGFloat = 20
    static let cardCornerRadiusSmall: CGFloat = 12
    static let pillCornerRadius: CGFloat = 18

    // MARK: - Spacing

    static let gridSpacing: CGFloat = 14
    static let sectionSpacing: CGFloat = 16
    static let horizontalPadding: CGFloat = 16
    static let verticalPadding: CGFloat = 16


    // MARK: - Card

    static let cardMinHeight: CGFloat = 140

    // MARK: - Colors

    static let cardBackground = Color(.systemGray6)
    static let greetingColor = Color(.systemGray)
    static let currentDayBackground = Color(.label)
    static let currentDayForeground = Color(.systemBackground)

    // MARK: - Fonts

    static let greetingFont: Font = .title2
    static let subtitleFont: Font = .title.bold()
    static let streakNumberFont: Font = .system(size: 56, weight: .bold, design: .rounded)
    static let streakLabelFont: Font = .subheadline
    static let habitNameFont: Font = .subheadline
    static let dayLabelFont: Font = .caption
    static let dayNumberFont: Font = .callout.bold()

    // MARK: - Greeting

    /// Returns a time-appropriate greeting for the current hour.
    static func greeting(for name: String) -> String {
        let hour = Calendar.current.component(.hour, from: .now)
        let timeOfDay: String
        switch hour {
        case 5..<12:
            timeOfDay = "Good Morning"
        case 12..<17:
            timeOfDay = "Good Afternoon"
        case 17..<22:
            timeOfDay = "Good Evening"
        default:
            timeOfDay = "Good Night"
        }
        return "\(timeOfDay), \(name)"
    }

    // MARK: - Motivational Phrases

    private static let motivationalPhrases: [String] = [
        "Let's get something\ndone today!",
        "One day at a time.\nYou've got this!",
        "Show up for yourself\ntoday.",
        "Every streak starts\nwith day one.",
        "Your future self will\nthank you.",
        "Build the life you\nwant, habit by habit.",
        "Keep going - you're\non a roll!",
        "Make today count.",
    ]

    /// Returns a random motivational phrase.
    static func randomMotivationalPhrase() -> String {
        motivationalPhrases.randomElement() ?? "Let's get something\ndone today!"
    }
}
