//
//  DayDetailView.swift
//  habittracker
//
//  Created by Marcus Obweger on 05.08.26.
//

import SwiftUI
import SwiftData

/// Displays the completion details for a specific day, or prompts the user to review it.
struct DayDetailView: View {
    let date: Date
    @Query private var allHabits: [Habit]

    private var formattedDate: String {
        date.formatted(.dateTime.weekday(.wide).day().month(.wide).year())
    }
    
    /// Habits that were created on or before the selected date
    private var eligibleHabits: [Habit] {
        let calendar = Calendar.current
        let targetStart = calendar.startOfDay(for: date)
        return allHabits.filter { habit in
            let createdStart = calendar.startOfDay(for: habit.createdAt)
            return targetStart >= createdStart
        }
    }
    
    private var isReviewable: Bool {
        let calendar = Calendar.current
        let targetStart = calendar.startOfDay(for: date)
        return targetStart <= AppTheme.latestReviewableDate
    }
    
    private var needsReview: Bool {
        isReviewable && eligibleHabits.contains { $0.needsReview(for: date) }
    }
    
    private var completedCount: Int {
        let calendar = Calendar.current
        return eligibleHabits.filter { habit in
            habit.entries.contains { 
                calendar.isDate($0.date, inSameDayAs: date) && $0.isCompleted 
            }
        }.count
    }

    var body: some View {
        Group {
            if eligibleHabits.isEmpty {
                ContentUnavailableView(
                    "No Habits Yet",
                    systemImage: "calendar.badge.exclamationmark",
                    description: Text("You didn't have any habits created on this date.")
                )
            } else if !isReviewable {
                ContentUnavailableView(
                    "Check Back Later",
                    systemImage: "clock",
                    description: Text("You can review this day tomorrow at \(AppTheme.reviewHour):00.")
                )
            } else if needsReview {
                ContentUnavailableView(
                    "Needs Review",
                    systemImage: "list.bullet.clipboard",
                    description: Text("You haven't reviewed your habits for this day yet.")
                )
                .overlay(alignment: .bottom) {
                    NavigationLink(destination: HabitReviewView(date: date)) {
                        Text("Review Now")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(.black, in: Capsule())
                            .padding(.horizontal, AppTheme.horizontalPadding)
                            .padding(.bottom, 40)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: AppTheme.sectionSpacing) {
                    // Progress Bar (Fixed at top)
                    VStack(spacing: 8) {
                        HStack {
                            Text("Completed")
                                .font(.headline)
                            Spacer()
                            Text("\(completedCount) / \(eligibleHabits.count)")
                                .font(.subheadline.bold())
                                .foregroundStyle(.secondary)
                        }
                        
                        ProgressView(value: Double(completedCount), total: Double(eligibleHabits.count))
                            .progressViewStyle(.linear)
                            .tint(.primary)
                    }
                    .padding()
                    .background(AppTheme.cardBackground, in: .rect(cornerRadius: AppTheme.cardCornerRadius))
                    .padding(.horizontal, AppTheme.horizontalPadding)
                    .padding(.top, AppTheme.verticalPadding)
                    
                    // Habit List (Scrollable)
                    ScrollView {
                        VStack(spacing: AppTheme.gridSpacing) {
                            ForEach(eligibleHabits) { habit in
                                CompactHabitCard(habit: habit, date: date)
                            }
                        }
                        .padding(.horizontal, AppTheme.horizontalPadding)
                        .padding(.bottom, AppTheme.verticalPadding)
                    }
                }
            }
        }
        .navigationTitle(formattedDate)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Habit.self, HabitEntry.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    let habit = Habit(name: "Sample Habit", createdAt: .now)
    container.mainContext.insert(habit)
    try! container.mainContext.save()

    return NavigationStack {
        DayDetailView(date: .now)
    }
    .modelContainer(container)
}
