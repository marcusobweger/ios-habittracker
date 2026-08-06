//
//  HabitEntry.swift
//  habittracker
//
//  Created by Marcus Obweger on 31.07.26.
//

import Foundation
import SwiftData

@Model
final class HabitEntry {
    var date: Date
    var habit: Habit?
    var isCompleted: Bool

    init(date: Date = .now, habit: Habit? = nil, isCompleted: Bool = true) {
        self.date = date
        self.habit = habit
        self.isCompleted = isCompleted
    }
}
