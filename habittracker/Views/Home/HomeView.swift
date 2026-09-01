//
//  HomeView.swift
//  habittracker
//
//  Created by Marcus Obweger on 31.07.26.
//

import SwiftUI
import SwiftData

/// The main homepage showing the date strip, greeting, and habit card grid.
struct HomeView: View {
    @Query(sort: \Habit.createdAt) private var habits: [Habit]
    @AppStorage("userName") private var userName = "Friend"
//    @AppStorage("isOnboardingCompleted") private var isOnboardingCompleted = true
    
    @State private var isShowingAddSheet = false
    @State private var selectedDate: Date?
    @State private var habitToEdit: Habit?
    @State private var motivationalPhrase = AppTheme.randomMotivationalPhrase()

    private let columns = [
        GridItem(.flexible(), spacing: AppTheme.gridSpacing),
        GridItem(.flexible(), spacing: AppTheme.gridSpacing)
    ]

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: AppTheme.sectionSpacing) {
                dateStrip

                greetingSection

                habitGrid
                
            }
            .padding(.top, AppTheme.verticalPadding)
            .navigationDestination(item: $selectedDate) { date in
                DayDetailView(date: date)
            }
//            .toolbar {
//                ToolbarItem(placement: .topBarTrailing) {
//                    Button {
//                        isOnboardingCompleted = false
//                    } label: {
//                        Image(systemName: "arrow.counterclockwise.circle")
//                            .foregroundStyle(.secondary)
//                    }
//                }
//            }
        }
        .sheet(isPresented: $isShowingAddSheet) {
            AddHabitSheet()
        }
        .sheet(item: $habitToEdit) { habit in
            EditHabitSheet(habit: habit)
        }
    }

    // MARK: - Sections

    private var dateStrip: some View {
        DateStripView { date in
            selectedDate = date
        }
    }

    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(AppTheme.greeting(for: userName.isEmpty ? "Friend" : userName))
                .font(AppTheme.greetingFont)
                .foregroundStyle(AppTheme.accentSecondary)

            Text(motivationalPhrase)
                .font(AppTheme.subtitleFont)
        }
        .padding(.horizontal, AppTheme.horizontalPadding)
    }

    private var habitGrid: some View {
        ScrollView(showsIndicators: false) {
            LazyVGrid(columns: columns, spacing: AppTheme.gridSpacing) {
                ForEach(habits) { habit in
                    HabitCardView(habit: habit)
                        .onTapGesture {
                            habitToEdit = habit
                        }
                }
                
                AddHabitCardView {
                    isShowingAddSheet = true
                }
            }
            .padding(.horizontal, AppTheme.horizontalPadding)
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: Habit.self, inMemory: true)
}
