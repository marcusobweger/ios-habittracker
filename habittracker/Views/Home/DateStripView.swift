//
//  DateStripView.swift
//  habittracker
//
//  Created by Marcus Obweger on 31.07.26.
//

import SwiftUI

/// Horizontally scrollable row showing the last 30 days with today highlighted.
struct DateStripView: View {
    let onDateSelected: (Date) -> Void

    private let calendar = Calendar.current
    private let today = Date.now

    /// The last 30 days ending with today.
    private var days: [Date] {
        (0..<30).reversed().compactMap { offset in
            calendar.date(byAdding: .day, value: -offset, to: today)
        }
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(days, id: \.self) { date in
                    DayColumn(
                        date: date,
                        isToday: calendar.isDateInToday(date),
                        action: { onDateSelected(date) }
                    )
                }
            }
            .padding(.horizontal, AppTheme.horizontalPadding)
        }
        .defaultScrollAnchor(.trailing)
    }
}

// MARK: - Day Column

private struct DayColumn: View {
    let date: Date
    let isToday: Bool
    let action: () -> Void

    private var dayAbbreviation: String {
        date.formatted(.dateTime.weekday(.abbreviated))
            .prefix(2)
            .description
    }

    private var dayNumber: String {
        date.formatted(.dateTime.day())
    }

    var body: some View {
        Button(action: action) {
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
}

#Preview {
    DateStripView { _ in }
}
