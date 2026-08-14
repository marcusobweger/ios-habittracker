//
//  HabitReviewView.swift
//  habittracker
//
//  Created by Marcus Obweger on 06.08.26.
//

import SwiftUI
import SwiftData

/// Presents each unreviewed habit one at a time with Yes/No buttons.
/// Auto-dismisses when all habits for the given date have been reviewed.
struct HabitReviewView: View {
    let date: Date
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @AppStorage("userName") private var userName = "Friend"
    @Query(sort: \Habit.createdAt) private var allHabits: [Habit]

    @State private var unreviewedHabits: [Habit] = []
    @State private var currentIndex = 0
    @State private var isComplete = false
    @State private var completionPhrase = AppTheme.randomMotivationalPhrase()
    @State private var completedInSession = 0


    private var currentHabit: Habit? {
        guard currentIndex < unreviewedHabits.count else { return nil }
        return unreviewedHabits[currentIndex]
    }

    private var formattedDate: String {
        date.formatted(date: .complete, time: .omitted)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.verticalPadding) {
            if isComplete {
                // Completion screen
                // Progress Bar (Fixed at top)
                AnimatedProgressBar(
                    completed: completedInSession,
                    total: unreviewedHabits.count
                )
                .padding(.horizontal, AppTheme.horizontalPadding)
                .padding(.top, AppTheme.verticalPadding)

                Spacer()

                VStack(spacing: AppTheme.verticalPadding) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.primary)

                    Text("You're doing great, \(userName.isEmpty ? "Friend" : userName)!")
                        .font(.title2)
                        .bold()
                        .multilineTextAlignment(.center)
                    
                    Text(completionPhrase)
                        .font(.title2)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)

                Spacer()

                Button(action: dismiss.callAsFunction) {
                    Text("Keep Going")
                        .font(.headline)
                        .foregroundStyle(AppTheme.foreground)
                        .frame(maxWidth: .infinity, minHeight: 56, maxHeight: 56)
                        .background(AppTheme.background, in: Capsule())
                }
                .padding(.horizontal, AppTheme.horizontalPadding)
                .padding(.bottom, 40)

            } else if let habit = currentHabit {
                // Habit card — name centered vertically
                VStack {
                    Spacer()

                    Text(habit.name)
                        .font(.title2)
                        .bold()
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    Spacer()
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: 240)
                .background(AppTheme.accentPrimary, in: .rect(cornerRadius: AppTheme.cardCornerRadius))
                .padding(.horizontal, AppTheme.horizontalPadding)
                .padding(.top, 24)
                .id(habit.id)
                .transition(.push(from: .trailing))

                Spacer()

                // Question
                Text("Did you complete \"\(habit.name)\" on that day?")
                    .font(.title2)
                    .bold()
                    .padding(.horizontal, AppTheme.horizontalPadding)
                

                // Yes/No buttons
                HStack(spacing: AppTheme.gridSpacing) {
                    // No button — gray circle with X
                    Button(action: { recordReview(isCompleted: false) }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 24))
                            .foregroundStyle(.primary)
                            .frame(width: 56, height: 56)
                            .background(AppTheme.accentPrimary, in: Circle())
                    }

                    // Yes button — black capsule with checkmark
                    Button(action: { recordReview(isCompleted: true) }) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 24))
                            .foregroundStyle(AppTheme.foreground)
                            .frame(maxWidth: .infinity, minHeight: 56, maxHeight: 56)
                            .background(AppTheme.background, in: Capsule())
                    }
                }
                .padding(.horizontal, AppTheme.horizontalPadding)

                .padding(.bottom, 40)
            }
        }
        .navigationTitle(formattedDate)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            unreviewedHabits = allHabits.filter { $0.needsReview(for: date) }
        }
    }

    private func recordReview(isCompleted: Bool) {
        guard let habit = currentHabit else { return }

        let calendar = Calendar.current
        let normalizedDate = calendar.startOfDay(for: date)
        let entry = HabitEntry(date: normalizedDate, habit: habit, isCompleted: isCompleted)
        modelContext.insert(entry)
        try? modelContext.save()
        
        if isCompleted {
            completedInSession += 1
        }

        if currentIndex < unreviewedHabits.count - 1 {
            withAnimation(.smooth(duration: 0.3)) {
                currentIndex += 1
            }
        } else {
            // Last habit reviewed — show completion screen
            withAnimation(.smooth(duration: 0.5)) {
                isComplete = true
            }
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Habit.self, HabitEntry.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    // Insert sample habits
    let habits = ["Don't smoke", "Drink 6 glasses of water", "Read 20 pages"]
    for name in habits {
        let habit = Habit(name: name, createdAt: Calendar.current.date(byAdding: .day, value: -7, to: .now)!)
        container.mainContext.insert(habit)
    }
    try! container.mainContext.save()

    let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Calendar.current.startOfDay(for: .now))!

    return NavigationStack {
        HabitReviewView(date: yesterday)
    }
    .modelContainer(container)
}
