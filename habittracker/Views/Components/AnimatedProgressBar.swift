//
//  AnimatedProgressBar.swift
//  habittracker
//
//  Created by Marcus Obweger on 08.08.26.
//

import SwiftUI

/// A reusable component that displays a progress bar that smoothly slides from 0.
struct AnimatedProgressBar: View {
    let completed: Int
    let total: Int
    
    @State private var animatedProgress: Double = 0.0
    
    private var targetProgress: Double {
        guard total > 0 else { return 0 }
        return Double(completed) / Double(total)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Completed")
                    .font(.headline)
                Spacer()
                Text("\(completed) / \(total)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.secondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background track
                    Capsule()
                        .fill(AppTheme.accentPrimary)
                        .frame(height: 8)
                    
                    // Animated fill
                    Capsule()
                        .fill(AppTheme.background)
                        .frame(width: max(0, geometry.size.width * CGFloat(animatedProgress)), height: 8)
                }
            }
            .frame(height: 6)
        }
        .padding()
        .background(AppTheme.accentPrimary, in: .rect(cornerRadius: AppTheme.cardCornerRadius))
        .onAppear {
            // Start at 0, then animate to target
            animatedProgress = 0
            withAnimation(.easeOut(duration: 1.0).delay(0.2)) {
                animatedProgress = targetProgress
            }
        }
        .onChange(of: targetProgress) { _, newValue in
            // Animate any subsequent changes
            withAnimation(.easeOut(duration: 0.5)) {
                animatedProgress = newValue
            }
        }
    }
}

#Preview {
    AnimatedProgressBar(completed: 3, total: 5)
        .padding()
}
