//
//  Habit.swift
//  habittracker
//
//  Created by Marcus Obweger on 31.07.26.
//

import Foundation
import SwiftData

@Model
final class Habit {
    var name: String
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \HabitEntry.habit)
    var entries: [HabitEntry]

    init(name: String, createdAt: Date = .now) {
        self.name = name
        self.createdAt = createdAt
        self.entries = []
    }

    /// Counts consecutive completed reviews backward from the most recent.
    /// Unreviewed days (no entry) pause the streak. A "No" (isCompleted == false) resets it.
    var currentStreak: Int {
        let calendar = Calendar.current

        // Group entries by calendar day, keeping one per day
        var entriesByDay: [Date: HabitEntry] = [:]
        for entry in entries {
            let day = calendar.startOfDay(for: entry.date)
            if let existing = entriesByDay[day] {
                // Keep the most recent entry if duplicates exist
                if entry.date > existing.date {
                    entriesByDay[day] = entry
                }
            } else {
                entriesByDay[day] = entry
            }
        }

        // Sort days newest first
        let sortedDays = entriesByDay.keys.sorted(by: >)

        var streak = 0
        for day in sortedDays {
            guard let entry = entriesByDay[day] else { continue }
            if entry.isCompleted {
                streak += 1
            } else {
                break
            }
        }
        return streak
    }

    /// Total number of times this habit was marked as completed.
    var completionCount: Int {
        entries.filter(\.isCompleted).count
    }

    /// Whether the habit has been completed today.
    var isCompletedToday: Bool {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        return entries.contains { calendar.startOfDay(for: $0.date) == today && $0.isCompleted }
    }

    /// Whether this habit still needs a review for the given date.
    func needsReview(for date: Date) -> Bool {
        let calendar = Calendar.current
        let targetStart = calendar.startOfDay(for: date)
        let createdStart = calendar.startOfDay(for: createdAt)

        // Cannot review days before the habit was created
        guard targetStart >= createdStart else { return false }

        // Cannot review days in the future
        let todayStart = calendar.startOfDay(for: .now)
        guard targetStart <= todayStart else { return false }

        // Needs review if no entry exists for this date
        return !entries.contains { calendar.startOfDay(for: $0.date) == targetStart }
    }
}
