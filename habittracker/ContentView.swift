//
//  ContentView.swift
//  habittracker
//
//  Created by Marcus Obweger on 31.07.26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("isOnboardingCompleted") private var isOnboardingCompleted = false
    @State private var selectedTab: AppTab = .habits

    var body: some View {
        if !isOnboardingCompleted {
            OnboardingView()
        } else {
            TabView(selection: $selectedTab) {
                Tab("Habits", systemImage: "square.grid.2x2", value: .habits) {
                    HomeView()
                }
                Tab("Review", systemImage: "list.bullet.rectangle.portrait", value: .reflect) {
                    ReflectView()
                }
            }
            .tint(.primary)
        }
    }
}

// MARK: - Tab Enum

enum AppTab {
    case habits
    case reflect
}

#Preview {
    ContentView()
        .modelContainer(for: Habit.self, inMemory: true)
}
