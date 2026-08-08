//
//  CompactHabitCard.swift
//  habittracker
//
//  Created by Marcus Obweger on 06.08.26.
//

import SwiftUI

/// A compact card showing the habit name, current streak, and whether it was completed on a specific date.
struct CompactHabitCard: View {
    let habit: Habit
    let date: Date
    
    private var isCompletedOnDate: Bool {
        let calendar = Calendar.current
        return habit.entries.contains { 
            calendar.isDate($0.date, inSameDayAs: date) && $0.isCompleted 
        }
    }
    
    var body: some View {
        HStack(spacing: AppTheme.gridSpacing) {
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(AppTheme.habitNameFont.weight(.semibold))
                    .foregroundStyle(.primary)
                
                HStack(alignment: .lastTextBaseline, spacing: 12) {
                    // Streak
                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        Text("\(habit.currentStreak)")
                            .font(AppTheme.streakLabelFont.bold())
                        Text("Streak")
                            .font(.caption)
                    }
                    
                    // Total Completions
                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        Text("\(habit.completionCount)")
                            .font(AppTheme.streakLabelFont.bold())
                        Text("Total")
                            .font(.caption)
                    }
                }
                .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if isCompletedOnDate {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .background(Circle().fill(.black))
            } else {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground, in: .rect(cornerRadius: AppTheme.cardCornerRadius))
    }
}
