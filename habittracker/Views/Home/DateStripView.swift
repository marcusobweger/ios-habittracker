//
//  DateStripView.swift
//  habittracker
//
//  Created by Marcus Obweger on 31.07.26.
//

import SwiftUI

/// Horizontal row showing the past week of dates with today highlighted.
struct DateStripView: View {
    private let calendar = Calendar.current
    private let today = Date.now

    /// The last 7 days ending with today.
    private var days: [Date] {
        (0..<7).reversed().compactMap { offset in
            calendar.date(byAdding: .day, value: -offset, to: today)
        }
    }

    var body: some View {
        HStack() {
            ForEach(days, id: \.self) { date in
                DayColumn(date: date, isToday: calendar.isDateInToday(date))
                if date != days.last {
                    Spacer()
                }
            }
        }
        .padding(.horizontal, AppTheme.horizontalPadding)
    }
}

// MARK: - Day Column

private struct DayColumn: View {
    let date: Date
    let isToday: Bool

    private var dayAbbreviation: String {
        date.formatted(.dateTime.weekday(.abbreviated))
            .prefix(2)
            .description
    }

    private var dayNumber: String {
        date.formatted(.dateTime.day())
    }

    var body: some View {
        VStack(spacing: 4) {
            Text(dayAbbreviation)
                .font(AppTheme.dayLabelFont)
                .foregroundStyle(.secondary)

            Text(dayNumber)
                .font(AppTheme.dayNumberFont)
                .foregroundStyle(isToday ? AppTheme.currentDayForeground : .primary)
                .frame(width: 36, height: 36)
                .background {
                    if isToday {
                        Circle()
                            .fill(AppTheme.currentDayBackground)
                    }
                }
        }
    }
}

#Preview {
    DateStripView()
}
