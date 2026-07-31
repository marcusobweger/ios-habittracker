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

    /// Calculates the current streak by counting consecutive completed days
    /// backward from today.
    var currentStreak: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        // Collect all unique completion dates as start-of-day
        let completedDays: Set<Date> = Set(
            entries.map { calendar.startOfDay(for: $0.date) }
        )

        guard completedDays.contains(today) else { return 0 }

        var streak = 1
        var checkDate = today

        while let previousDay = calendar.date(byAdding: .day, value: -1, to: checkDate),
              completedDays.contains(previousDay) {
            streak += 1
            checkDate = previousDay
        }

        return streak
    }

    /// Whether the habit has been completed today.
    var isCompletedToday: Bool {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        return entries.contains { calendar.startOfDay(for: $0.date) == today }
    }
}
