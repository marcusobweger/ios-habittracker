//
//  ContentView.swift
//  habittracker
//
//  Created by Marcus Obweger on 31.07.26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selectedTab: AppTab = .habits

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Habits", systemImage: "square.grid.2x2", value: .habits) {
                HomeView()
            }
            Tab("Reflect", systemImage: "text.book.closed", value: .reflect) {
                ReflectPlaceholderView()
            }
        }
        .tabViewStyle(.tabBarOnly)
        .tint(.primary)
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
