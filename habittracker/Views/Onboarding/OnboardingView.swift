//
//  OnboardingView.swift
//  habittracker
//
//  Created by Marcus Obweger on 08.08.26.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("isOnboardingCompleted") private var isOnboardingCompleted = false
    @AppStorage("userName") private var userName = ""
    @AppStorage("userGoals") private var userGoals = ""

    @State private var currentStep = 0
    @State private var selectedGoals: Set<String> = []
    
    let goalsOptions = [
        "Build new habits",
        "Quit an addiction",
        "Be more productive",
        "Improve health",
        "Focus on mental wellbeing"
    ]

    var body: some View {
        VStack {
            // Progress Indicator
            ProgressView(value: Double(currentStep + 1), total: 3.0)
                .progressViewStyle(.linear)
                .tint(.primary)
                .padding(.horizontal, AppTheme.horizontalPadding*8)
                .padding(.top, AppTheme.verticalPadding)
                .animation(.snappy(duration: 0.3), value: currentStep)

            TabView(selection: $currentStep) {
                nameStep.tag(0)
                goalsStep.tag(1)
                notificationsStep.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.snappy(duration: 0.3), value: currentStep)
        }
        .onAppear {
            // Load existing goals if any
            let savedGoals = userGoals.split(separator: ",").map(String.init)
            selectedGoals = Set(savedGoals)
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
                .background(AppTheme.cardBackground, in: .capsule)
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
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(userName.trimmingCharacters(in: .whitespaces).isEmpty ? Color(.systemGray3) : Color.black, in: Capsule())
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
                        if selectedGoals.contains(goal) {
                            selectedGoals.remove(goal)
                        } else {
                            selectedGoals.insert(goal)
                        }
                    }) {
                        HStack {
                            Text(goal)
                                .font(.body.weight(.medium))
                            Spacer()
                            if selectedGoals.contains(goal) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.primary)
                            }
                        }
                        .padding()
                        .background(
                            selectedGoals.contains(goal) ? Color.primary.opacity(0.1) : AppTheme.cardBackground,
                            in: .capsule
                        )
                        .overlay(
                            Capsule()
                                .strokeBorder(selectedGoals.contains(goal) ? Color.primary : Color.clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Spacer()
            
            Button(action: nextStep) {
                Text("Next")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(selectedGoals.isEmpty ? Color(.systemGray3) : Color.black, in: Capsule())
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
            
            VStack(spacing: 16) {
                Button(action: finishOnboarding) {
                    Text("Allow Notifications")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(Color.black, in: Capsule())
                }
                
                Button(action: finishOnboarding) {
                    Text("Skip for now")
                        .font(.headline)
                        .foregroundStyle(Color.secondary)
                }
            }
            .padding(.bottom, 40)
        }
        .padding(.horizontal, AppTheme.horizontalPadding)
    }
    
    // MARK: - Actions
    
    private func nextStep() {
        withAnimation {
            currentStep += 1
        }
    }
    
    private func finishOnboarding() {
        userGoals = selectedGoals.joined(separator: ",")
        withAnimation {
            isOnboardingCompleted = true
        }
    }
}

#Preview {
    OnboardingView()
}
