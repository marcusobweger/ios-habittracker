//
//  ReflectPlaceholderView.swift
//  habittracker
//
//  Created by Marcus Obweger on 31.07.26.
//

import SwiftUI

/// Placeholder view for the Reflect tab — to be built out later.
struct ReflectPlaceholderView: View {
    var body: some View {
        ContentUnavailableView(
            "Reflect",
            systemImage: "text.book.closed",
            description: Text("Daily reflections are coming soon.")
        )
    }
    
    private var dateStrip: some View {
        DateStripView()
    }
}



#Preview {
    ReflectPlaceholderView()
}
