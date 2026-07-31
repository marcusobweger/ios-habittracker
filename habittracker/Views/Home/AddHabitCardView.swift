//
//  AddHabitCardView.swift
//  habittracker
//
//  Created by Marcus Obweger on 31.07.26.
//

import SwiftUI

/// A "+" card that triggers the add-habit flow when tapped.
struct AddHabitCardView: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack {
                Spacer()

                Image(systemName: "plus")
                    .font(.system(size: 36, weight: .light))
                    .foregroundStyle(.gray)

                Spacer()
            }
            .frame(maxWidth: .infinity, minHeight: AppTheme.cardMinHeight)
            .background(AppTheme.cardBackground, in: .rect(cornerRadius: AppTheme.cardCornerRadius))
        }
        .accessibilityLabel("Add new habit")
    }
}

#Preview {
    AddHabitCardView { }
        .padding()
}
