//
//  AddHabitSheet.swift
//  habittracker
//
//  Created by Marcus Obweger on 31.07.26.
//

import SwiftUI
import SwiftData

/// Modal sheet for creating a new habit.
struct AddHabitSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var habitName = ""

    @FocusState private var isNameFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Habit name", text: $habitName)
                        .focused($isNameFocused)
                }
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: dismiss.callAsFunction)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: saveHabit)
                        .disabled(habitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .bold()
                }
            }
            .onAppear {
                isNameFocused = true
            }
        }
        .presentationDetents([.medium])
    }

    private func saveHabit() {
        let trimmedName = habitName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        let habit = Habit(name: trimmedName)
        modelContext.insert(habit)
        dismiss()
    }
}

#Preview {
    AddHabitSheet()
        .modelContainer(for: Habit.self, inMemory: true)
}
