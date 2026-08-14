//
//  EditHabitSheet.swift
//  habittracker
//
//  Created by Marcus Obweger on 05.08.26.
//

import SwiftUI
import SwiftData

/// Modal sheet for editing or deleting an existing habit.
struct EditHabitSheet: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var isShowingDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Habit name", text: $habit.name)
                }

                Section {
                    Button(action: {isShowingDeleteConfirmation = true}) {
                            Label("Delete", systemImage: "trash")
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(AppTheme.foreground)
                    .listRowBackground(AppTheme.background)
                }
            }
            .alert(
                "Delete \"\(habit.name)\"?",
                isPresented: $isShowingDeleteConfirmation
            ) {
                Button("Delete", role: .destructive, action: deleteHabit)
            } message: {
                Text("This will permanently delete this habit and all its entries.")
            }
            .navigationTitle("Edit Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: dismiss.callAsFunction)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func deleteHabit() {
        modelContext.delete(habit)
        dismiss()
    }
}

#Preview {
    EditHabitSheet(habit: Habit(name: "Example Habit"))
        .modelContainer(for: Habit.self, inMemory: true)
}
