//
//  OnboardingView.swift
//  habittracker
//
//  Created by Marcus Obweger on 08.08.26.
//

import SwiftUI
import SwiftData

struct OnboardingView: View {
    @AppStorage("isOnboardingCompleted") private var isOnboardingCompleted = false
    @AppStorage("userName") private var userName = ""
    @AppStorage("userGoals") private var userGoals = ""
    @Environment(\.modelContext) private var modelContext

    @State private var currentStep = 0
    @State private var selectedGoals: Set<String> = []
    @State private var isCompletionVisible = false
    
    let goalsOptions = [
        "Build new habits",
        "Quit an addiction",
        "Be more productive",
        "Improve health",
        "Focus on mental wellbeing"
    ]

    var body: some View {
        VStack {
            // Top Bar
            ZStack {
                // Progress Indicator (Perfectly centered)
                ProgressView(value: Double(currentStep + 1), total: 4.0)
                    .progressViewStyle(.linear)
                    .tint(AppTheme.background)
                    .padding(.horizontal, AppTheme.horizontalPadding * 6)
                    .animation(.smooth(duration: 0.3), value: currentStep)
                
                // Back Button (Left aligned)
                HStack {
                    Button(action: previousStep) {
                        Image(systemName: "chevron.left")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(AppTheme.background)
                            .padding(8)
                            .contentShape(Rectangle())
                    }
                    .opacity(currentStep > 0 ? 1 : 0)
                    .disabled(currentStep == 0)
                    
                    Spacer()
                }
            }
            .padding(.horizontal, AppTheme.horizontalPadding)
            .padding(.top, 8)
            
            GeometryReader { geometry in
                HStack(spacing: 0) {
                    nameStep
                        .frame(width: geometry.size.width)
                    goalsStep
                        .frame(width: geometry.size.width)
                    notificationsStep
                        .frame(width: geometry.size.width)
                    completionStep
                        .frame(width: geometry.size.width)
                }
                .offset(x: -CGFloat(currentStep) * geometry.size.width)
                .animation(.smooth(duration: 0.3), value: currentStep)
            }
        }
        .onAppear {
            // Load existing goals if any
            let savedGoals = userGoals.split(separator: ",").map(String.init)
            selectedGoals = Set(savedGoals)
        }
        .onChange(of: currentStep) { _, newValue in
            if newValue == 3 {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.4).delay(0.2)) {
                    isCompletionVisible = true
                }
            } else {
                isCompletionVisible = false
            }
        }
    }
    
    // MARK: - Steps
    
    private var nameStep: some View {
        VStack(alignment: .leading, spacing: AppTheme.sectionSpacing) {
            Spacer()
            
            Text("Let's get started.")
                .font(.largeTitle.bold())
            
            Text("What should we call you?")
                .font(.title3)
                .foregroundStyle(.secondary)
            
            TextField("Your Name", text: $userName)
                .font(.title2)
                .padding()
                .background(AppTheme.accentPrimary, in: .capsule)
                .submitLabel(.next)
                .onSubmit {
                    if !userName.trimmingCharacters(in: .whitespaces).isEmpty {
                        nextStep()
                    }
                }
            
            Spacer()
            
            Button(action: nextStep) {
                Text("Next")
                    .font(.headline)
                    .foregroundStyle(AppTheme.foreground)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(userName.trimmingCharacters(in: .whitespaces).isEmpty ? AppTheme.accentSecondary : AppTheme.background, in: Capsule())
            }
            .disabled(userName.trimmingCharacters(in: .whitespaces).isEmpty)
            .padding(.bottom, 40)
        }
        .padding(.horizontal, AppTheme.horizontalPadding)
    }
    
    private var goalsStep: some View {
        VStack(alignment: .leading, spacing: AppTheme.sectionSpacing) {
            Spacer()
            
            Text("What do you want to achieve?")
                .font(.largeTitle.bold())
            
            Text("Select all that apply.")
                .font(.title3)
                .foregroundStyle(.secondary)
            
            VStack(alignment: .leading, spacing: 12) {
                ForEach(goalsOptions, id: \.self) { goal in
                    Button(action: {
                        var transaction = Transaction()
                        transaction.disablesAnimations = true
                        withTransaction(transaction) {
                            if selectedGoals.contains(goal) {
                                selectedGoals.remove(goal)
                            } else {
                                selectedGoals.insert(goal)
                            }
                        }
                    }) {
                        HStack {
                            Text(goal)
                                .font(.body.weight(.medium))
                            Spacer()
                            if selectedGoals.contains(goal) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(AppTheme.background)
                            }
                        }
                        .padding()
                        .background( AppTheme.accentPrimary, in: .capsule)
                        .overlay(
                            Capsule()
                                .strokeBorder(selectedGoals.contains(goal) ? AppTheme.background : Color.clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Spacer()
            
            Button(action: nextStep) {
                Text("Next")
                    .font(.headline)
                    .foregroundStyle(AppTheme.foreground)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(selectedGoals.isEmpty ? AppTheme.accentSecondary : AppTheme.background, in: Capsule())
            }
            .disabled(selectedGoals.isEmpty)
            .padding(.bottom, 40)
        }
        .padding(.horizontal, AppTheme.horizontalPadding)
    }
    
    private var notificationsStep: some View {
        VStack(alignment: .leading, spacing: AppTheme.sectionSpacing) {
            Spacer()
     
            Image(systemName: "bell.badge.fill")
                .font(.system(size: 64))
                .foregroundStyle(.primary)
                .padding(.bottom, 16)
            
            
            Text("Never miss a review.")
                .font(.largeTitle.bold())
            
            Text("We'll send a quick reminder when it's time to review your day.")
                .font(.title3)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            VStack(spacing: 8) {
                Button(action: {
                    NotificationManager.shared.requestPermission { _ in
                        nextStep()
                    }
                }) {
                    Text("Allow Notifications")
                        .font(.headline)
                        .foregroundStyle(AppTheme.foreground)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(AppTheme.background, in: Capsule())
                }
                .padding(.bottom, 40)
                .overlay(alignment: .bottom) {
                    Button(action: nextStep) {
                        Text("Skip for now")
                            .font(.headline)
                            .foregroundStyle(AppTheme.accentSecondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 40, maxHeight: 40)
                }
                
            }
        }
        .padding(.horizontal, AppTheme.horizontalPadding)
    }
    
    // MARK: - Actions
    
    private var completionStep: some View {
        VStack(spacing: AppTheme.verticalPadding) {
            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 80))
                .foregroundStyle(.primary)
                .scaleEffect(isCompletionVisible ? 1.0 : 0.0)
                .opacity(isCompletionVisible ? 1.0 : 0.0)
                .padding(.bottom, 24)

            Text("All done!")
                .font(.largeTitle.bold())

            Text("You're all set, \(userName).")
                .font(.title3)
                .foregroundStyle(.secondary)
            
            Spacer()

            Button(action: finishOnboarding) {
                Text("Start Journey")
                    .font(.headline)
                    .foregroundStyle(AppTheme.foreground)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(AppTheme.background, in: Capsule())
            }
            .padding(.bottom, 40)
        }
        .padding(.horizontal, AppTheme.horizontalPadding)
    }
    
    private func previousStep() {
        if currentStep > 0 {
            currentStep -= 1
        }
    }
    
    private func nextStep() {
        withAnimation {
            currentStep += 1
        }
    }
    
    private func finishOnboarding() {
        userGoals = selectedGoals.joined(separator: ",")
        
        let sampleMap = [
            "Build new habits": "Read 10 pages",
            "Quit an addiction": "No smoking",
            "Be more productive": "Deep work for 2 hours",
            "Improve health": "Drink 2L of water",
            "Focus on mental wellbeing": "Meditate for 10 mins"
        ]
        
        // Pick up to 2 selected options to generate habits for
        let selectedOptions = Array(selectedGoals)
        let habitsToCreate = Array(selectedOptions.prefix(2))
        
        for option in habitsToCreate {
            if let habitName = sampleMap[option] {
                let newHabit = Habit(name: habitName)
                modelContext.insert(newHabit)
            }
        }
        
        withAnimation {
            isOnboardingCompleted = true
        }
    }
}

#Preview {
    OnboardingView()
}
