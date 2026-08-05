//
//  DayDetailView.swift
//  habittracker
//
//  Created by Marcus Obweger on 05.08.26.
//

import SwiftUI
import SwiftData

/// Placeholder view for a selected day's completion details.
/// Will later display habit completion status and progress for the given date.
struct DayDetailView: View {
    let date: Date

    private var formattedDate: String {
        date.formatted(.dateTime.weekday(.wide).day().month(.wide).year())
    }

    var body: some View {
        ContentUnavailableView(
            formattedDate,
            systemImage: "calendar",
            description: Text("Daily completion details will appear here.")
        )
        .navigationTitle(formattedDate)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    DayDetailView(date: .now)
        .modelContainer(for: Habit.self, inMemory: true)
}
