//
//  ReflectView.swift
//  habittracker
//
//  Created by Marcus Obweger on 05.08.26.
//

import SwiftUI
import SwiftData

/// Root view for the Reflect tab.
/// Shows a list of dates with unreviewed habits, or navigates directly
/// to the review screen if only one day needs attention.
struct ReflectView: View {
    @Query private var habits: [Habit]
    @State private var navigationPath = NavigationPath()
    @State private var hasAutoNavigated = false

    /// Dates in the last 30 days that have at least one unreviewed habit,
    /// filtered by the 6 AM review window.
    private var datesNeedingReview: [Date] {
        let calendar = Calendar.current
        let now = Date.now
        let today = calendar.startOfDay(for: now)
        let todayReviewTime = calendar.date(
            bySettingHour: AppTheme.reviewHour, minute: 0, second: 0, of: now
        )!

        // Latest date eligible for review based on the 6 AM cutoff
        let latestReviewable: Date
        if now >= todayReviewTime {
            // Past 6 AM today → yesterday is reviewable
            latestReviewable = calendar.date(byAdding: .day, value: -1, to: today)!
        } else {
            // Before 6 AM today → day before yesterday is the latest
            latestReviewable = calendar.date(byAdding: .day, value: -2, to: today)!
        }

        var dates: [Date] = []

        for offset in 0..<30 {
            guard let dateToCheck = calendar.date(byAdding: .day, value: -offset, to: latestReviewable) else {
                continue
            }

            let hasUnreviewed = habits.contains { $0.needsReview(for: dateToCheck) }
            if hasUnreviewed {
                dates.append(dateToCheck)
            }
        }

        return dates // Already sorted newest first
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            Group {
                if habits.isEmpty {
                    ContentUnavailableView(
                        "No Habits Yet",
                        systemImage: "list.bullet.rectangle.portrait",
                        description: Text("Add some habits on the Home tab to get started.")
                    )
                } else if datesNeedingReview.isEmpty {
                    ContentUnavailableView(
                        "All Caught Up!",
                        systemImage: "checkmark.seal.fill",
                        description: Text("You have reviewed all your habits.")
                    )
                } else {
                    ScrollView {
                        VStack(spacing: AppTheme.gridSpacing) {
                            ForEach(datesNeedingReview, id: \.self) { date in
                                NavigationLink(value: date) {
                                    ReviewDateCard(
                                        date: date,
                                        habitCount: unreviewedCount(for: date)
                                    )
                                }
                            }
                        }
                        .padding(.horizontal, AppTheme.horizontalPadding)
                    }
                }
            }
            .navigationTitle("Reflect")
            .navigationDestination(for: Date.self) { date in
                HabitReviewView(date: date)
            }
            .onAppear {
                if !hasAutoNavigated && datesNeedingReview.count == 1 {
                    navigationPath.append(datesNeedingReview[0])
                    hasAutoNavigated = true
                }
            }
        }
    }

    private func unreviewedCount(for date: Date) -> Int {
        habits.filter { $0.needsReview(for: date) }.count
    }
}

// MARK: - Review Date Card

/// A card showing a date and how many habits need review that day.
private struct ReviewDateCard: View {
    let date: Date
    let habitCount: Int

    private var isYesterday: Bool {
        Calendar.current.isDateInYesterday(date)
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                if isYesterday {
                    Text("Yesterday")
                        .font(.headline)
                        .foregroundStyle(.primary)
                } else {
                    Text(date.formatted(date: .complete, time: .omitted))
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                }

                Text("\(habitCount) \(habitCount == 1 ? "Habit" : "Habits")")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground, in: .rect(cornerRadius: AppTheme.cardCornerRadius))
    }
}
