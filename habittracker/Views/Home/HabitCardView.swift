//
//  HabitCardView.swift
//  habittracker
//
//  Created by Marcus Obweger on 31.07.26.
//

import SwiftUI
import SwiftData

/// A single habit card displaying the habit name and current streak.
struct HabitCardView: View {
    let habit: Habit

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Text(habit.name)
                    .font(AppTheme.habitNameFont)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.seal.fill")
                    Text("\(habit.completionCount)")
                }
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text("\(habit.currentStreak)")
                    .font(AppTheme.streakNumberFont)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText())
            
                Text("Streak")
                    .font(AppTheme.streakLabelFont)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, -10)
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: AppTheme.cardMinHeight, alignment: .leading)
        .background(AppTheme.accentPrimary, in: .rect(cornerRadius: AppTheme.cardCornerRadius))
    }
}

#Preview {
    let habit = Habit(name: "Drink 6 glasses of water")
    return HabitCardView(habit: habit)
        .padding()
        .modelContainer(for: Habit.self, inMemory: true)
}
