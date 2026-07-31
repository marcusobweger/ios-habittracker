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

    init(date: Date = .now, habit: Habit? = nil) {
        self.date = date
        self.habit = habit
    }
}
