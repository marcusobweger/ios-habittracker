# iOS Habit Tracker

A iOS habit-tracking app built natively with Swift and SwiftUI. Designed to help users build consistent daily routines, track streaks, and monitor personal self-improvement goals—completely offline with no third-party dependencies

## Screenshots

<img width="360" height="auto" alt="habit_app_home" src="https://github.com/user-attachments/assets/83529456-f30e-4c19-b26e-6b2a1241c9f5" /><img width="360" height="auto" alt="habit_app_calendar" src="https://github.com/user-attachments/assets/eb1271b8-1eca-452e-bbbc-19800df02b13" />

## Key Features

* Daily Habit Management: Create, customize, and log daily habits with an intuitive SwiftUI interface
* Streak & Progress Tracking: Automatically calculates current streaks and completion history to keep progress visible
* Onboarding Flow: Guided first-time user experience persisted across launches
* Private: All user data remains strictly on-device

## Tech Stack & Architecture

* Language: Swift
* UI Framework: SwiftUI
* Data Persistence: 
  * SwiftData: Relational modeling and local storage for habits, completion logs and historical records.
  * AppStorage: Lightweight persistence for user preferences and onboarding state.

## Getting Started

### Prerequisites
* macOS with Xcode 15.0+
* iOS 17.0+(required for SwiftData)

### Installation
1. Clone the repository
2. Open the project in Xcode
3. Select an iOS Simulator (e.g., iPhone 16) and press `Cmd + R` to build and run
