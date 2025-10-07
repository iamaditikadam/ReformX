//
//  HomeView.swift
//  ReformX
//
//  This is the main dashboard view that users see after completing setup.
//  It features a nutrition progress ring, daily exercise list, and custom
//  bottom navigation with animated tab selection.
//

import SwiftUI

// MARK: - Custom Shape for Bottom Navigation
// We need this because SwiftUI's built-in cornerRadius rounds all corners,
// but we want to round only the top corners of our bottom navigation bar
struct RoundedCorners: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Nutrition Progress Ring Component
// This creates a circular progress indicator that fills based on calorie consumption
// The color changes dynamically from green (good) to red (over goal) as progress increases
struct NutritionRing: View {
    let progress: Double
    let caloriesGoal: Int
    let caloriesConsumed: Int
    
    // Calculate color based on progress - green when under goal, red when over
    private var ringColor: Color {
        if progress <= 0.8 { return .green }      // Under 80% = green (good)
        else if progress <= 1.0 { return .orange } // 80-100% = orange (caution)
        else { return .red }                       // Over 100% = red (over goal)
    }
    
    var body: some View {
        ZStack {
            // Background circle (always visible)
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: 12)
                .frame(width: 120, height: 120)
            
            // Progress circle (fills based on consumption)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(ringColor, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .frame(width: 120, height: 120)
                .rotationEffect(.degrees(-90)) // Start from top instead of right
                .animation(.easeInOut(duration: 1.0), value: progress)
            
            // Center text showing current calories
            VStack(spacing: 2) {
                Text("\(caloriesConsumed)")
                    .font(.system(size: 24, weight: .bold))
                Text("of \(caloriesGoal)")
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundColor(.black)
        }
    }
}

// MARK: - Exercise Item Data Structure
// Each exercise has a title, system icon, and detail text for sets/reps
struct ExerciseItem: Identifiable {
    let id = UUID()
    let title: String
    let systemImage: String  // SF Symbol name for the exercise icon
    let detail: String       // Format: "3 sets × 12 reps"
}

// MARK: - Individual Exercise Row Component
// Displays a single exercise with icon, title, and details
// Each row is styled with a white background and subtle shadow
private struct ExerciseRow: View {
    let item: ExerciseItem
    
    var body: some View {
        HStack(spacing: 8) {
            // Exercise icon with circular background
            Image(systemName: item.systemImage)
                .resizable()
                .scaledToFit()
                .frame(width: 28, height: 28)
                .foregroundColor(.black)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white)
                )
                .shadow(color: .black.opacity(0.1), radius: 6, x: 0, y: 3)
            
            // Exercise title and details
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.black)
                Text(item.detail)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.black.opacity(0.6))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Exercise List Card Container
// This wraps all exercises in a single clickable card that navigates to the workout page
// The card has a white background, rounded corners, and shadow for depth
private struct ExerciseListCard: View {
    let exercises: [ExerciseItem]
    let accentPinkColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Card header with workout title and focus area
            Text("Workout of the Day")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.black)
                .padding(.horizontal, 20)
            Text("Chest and Shoulders")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
                .padding(.horizontal, 20)
            
            // Exercise list with dividers between items
            VStack(spacing: 0) {
                ForEach(Array(exercises.enumerated()), id: \.offset) { index, item in
                    ExerciseRow(item: item)
                        .padding(.horizontal, 20)
                    // Add divider between exercises (but not after the last one)
                    if index < exercises.count - 1 {
                        Divider()
                            .padding(.horizontal, 20)
                    }
                }
            }
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
            )
            .shadow(color: accentPinkColor.opacity(0.22), radius: 16, x: 0, y: 8)
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Main Home View
// This is the central dashboard that shows nutrition progress and daily exercises
// Users can access calorie logging, meals, and workout details from here
struct HomeView: View {
    // MARK: - State Management
    @StateObject private var authManager = AuthenticationManager.shared
    @StateObject private var dailyTrackingManager = DailyTrackingManager()
    @State private var activeSheet: SheetType?        // Controls which sheet is shown
    @State private var selectedTab: Int = 1           // Tracks which tab is selected for animations
    
    // MARK: - Constants & Data
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573) // #FB6F92
    
    // Sample exercise data - in a real app, this would come from a database
    private let exercises: [ExerciseItem] = [
        ExerciseItem(title: "Push Ups", systemImage: "figure.strengthtraining.traditional", detail: "3 sets × 12 reps"),
        ExerciseItem(title: "Bench Press", systemImage: "dumbbell", detail: "4 sets × 8–10 reps"),
        ExerciseItem(title: "Incline Press", systemImage: "arrow.up.right.circle", detail: "3 sets × 10–12 reps"),
        ExerciseItem(title: "Shoulder Press", systemImage: "figure.strengthtraining.functional", detail: "4 sets × 8–10 reps")
    ]
    
    private let bottomBarHeight: CGFloat = 110
    
    // MARK: - Computed Properties
    // Calculate progress percentage for the nutrition ring
    var progress: Double {
        dailyTrackingManager.getProgressPercentage()
    }
    
    // Get goal calories from user profile
    var caloriesGoal: Int {
        let goal = dailyTrackingManager.getGoalCaloriesToday()
        print("🔥 HomeView: caloriesGoal = \(goal)")
        return goal
    }
    
    // Get consumed calories from daily tracking
    var caloriesConsumed: Int {
        dailyTrackingManager.getTotalCaloriesToday()
    }
    
    // Get remaining calories
    var remainingCalories: Int {
        dailyTrackingManager.getRemainingCaloriesToday()
    }
    
    // Get user's display name
    var userDisplayName: String {
        authManager.currentUser?.displayName ?? "User"
    }
    
    // MARK: - Sheet Type Enumeration
    // This enum defines the different types of sheets we can present
    // Each case represents a different feature page (calories, meals, profile)
    enum SheetType: Identifiable {
        case logCalories  // Plus button - log food intake
        case meals        // Fork/knife button - browse meal options
        case profile      // Person button - user profile
        
        var id: Int {
            switch self {
            case .logCalories: return 0
            case .meals: return 1
            case .profile: return 2
            }
        }
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // MARK: - Main Content Area (Scrollable)
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // App header with logo and branding
                    HStack(spacing: 0) {
                        Text("Reform")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(accentPink)
                        Image("logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 42, height: 42)
                        
                        Spacer()
                        
                        // Debug buttons
                        HStack(spacing: 8) {
                            Button("Refresh") {
                                authManager.refreshUserData()
                                dailyTrackingManager.loadCurrentDay()
                            }
                            .font(.caption)
                            .foregroundColor(.blue)
                            
                            Button("+500") {
                                dailyTrackingManager.addCalories(500) { success, error in
                                    if success {
                                        print("✅ Added 500 calories")
                                    } else {
                                        print("❌ Failed to add calories: \(error ?? "Unknown error")")
                                    }
                                }
                            }
                            .font(.caption)
                            .foregroundColor(.green)
                            
                            Button("-200") {
                                dailyTrackingManager.removeCalories(200) { success, error in
                                    if success {
                                        print("✅ Removed 200 calories")
                                    } else {
                                        print("❌ Failed to remove calories: \(error ?? "Unknown error")")
                                    }
                                }
                            }
                            .font(.caption)
                            .foregroundColor(.red)
                            
                            Button("Recalc") {
                                authManager.recalculateAndUpdateGoalCalories { success, error in
                                    if success {
                                        print("✅ Goal calories recalculated")
                                        dailyTrackingManager.loadCurrentDay()
                                    } else {
                                        print("❌ Failed to recalculate: \(error ?? "Unknown error")")
                                    }
                                }
                            }
                            .font(.caption)
                            .foregroundColor(.orange)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 24)
                    .padding(.horizontal, 20)
                    
                    // Nutrition section with progress ring and macro breakdown
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Hey \(userDisplayName),")
                            .font(.system(size: 22, weight: .bold))
                        Text("Today's Nutrition")
                            .font(.system(size: 34, weight: .bold))

                        VStack(alignment: .leading, spacing: 16) {
                            HStack(alignment: .center, spacing: 24) {
                                // Left side: Animated progress ring
                                NutritionRing(progress: progress, caloriesGoal: caloriesGoal, caloriesConsumed: caloriesConsumed)
                                
                                // Right side: Macro breakdown (carbs, protein, fats)
                                VStack(alignment: .leading, spacing: 10) {
                                    Group {
                                        Text("Carbs")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundColor(.blue)
                                        Text("140 g")
                                    }
                                    Group {
                                        Text("Protein")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundColor(.purple)
                                        Text("27 g")
                                    }
                                    Group {
                                        Text("Fats")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundColor(.orange)
                                        Text("45 g")
                                    }
                                }
                                .foregroundColor(.black)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white)
                            )
                            .shadow(color: accentPink.opacity(0.2), radius: 14, x: 0, y: 8)
                            
                            // Daily calorie goal summary
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Daily Goal")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.secondary)
                                    Text("\(caloriesGoal) cal")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(.primary)
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .center, spacing: 4) {
                                    Text("Remaining")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.secondary)
                                    Text("\(remainingCalories) cal")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(remainingCalories >= 0 ? .green : .red)
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("Progress")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.secondary)
                                    Text("\(Int(progress * 100))%")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(progress <= 0.8 ? .green : progress <= 1.0 ? .orange : .red)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.gray.opacity(0.1))
                            )
                        }
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 20)
                    
                    // Workout section - entire card is clickable and navigates to workout page
                    NavigationLink(destination: WorkoutView()) {
                        ExerciseListCard(exercises: exercises, accentPinkColor: accentPink)
                    }
                    .buttonStyle(PlainButtonStyle()) // Removes default button styling
                    .padding(.bottom, bottomBarHeight + 20) // Space for bottom navigation
                }
            }
            
            // MARK: - Custom Bottom Navigation Bar
            // This is a custom implementation instead of using SwiftUI's TabView
            // It features animated tab selection and a prominent central action button
            VStack(spacing: 0) {
                HStack {
                    // Left: Meals button with animated selection state
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = 0
                            activeSheet = .meals
                        }
                    }) {
                        VStack(spacing: 4) {
                            Image(systemName: "fork.knife")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(selectedTab == 0 ? accentPink : .black)
                                .scaleEffect(selectedTab == 0 ? 1.1 : 1.0)
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTab)
                            
                            // Animated selection indicator
                            Circle()
                                .fill(selectedTab == 0 ? accentPink : Color.clear)
                                .frame(width: 4, height: 4)
                                .scaleEffect(selectedTab == 0 ? 1.0 : 0.0)
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTab)
                        }
                    }
                    .scaleEffect(selectedTab == 0 ? 1.05 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTab)
                    
                    Spacer()
                    
                    // Center: Main action button (plus icon) for logging calories
                    Button(action: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                            selectedTab = 1
                            activeSheet = .logCalories
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(accentPink)
                                .frame(width: 90, height: 90)
                                .shadow(color: accentPink.opacity(0.25), radius: 8, x: 0, y: 4)
                                .scaleEffect(selectedTab == 1 ? 1.1 : 1.0)
                                .animation(.spring(response: 0.4, dampingFraction: 0.6), value: selectedTab)
                            
                            Image(systemName: "plus")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundColor(.white)
                                .rotationEffect(.degrees(selectedTab == 1 ? 90 : 0))
                                .animation(.spring(response: 0.4, dampingFraction: 0.6), value: selectedTab)
                        }
                    }
                    .scaleEffect(selectedTab == 1 ? 1.05 : 1.0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.6), value: selectedTab)
                    
                    Spacer()
                    
                    // Right: Profile button with animated selection state
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = 2
                            activeSheet = .profile
                        }
                    }) {
                        VStack(spacing: 4) {
                            Image(systemName: "person.crop.circle")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(selectedTab == 2 ? accentPink : .black)
                                .scaleEffect(selectedTab == 2 ? 1.1 : 1.0)
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTab)
                            
                            // Animated selection indicator
                            Circle()
                                .fill(selectedTab == 2 ? accentPink : Color.clear)
                                .frame(width: 4, height: 4)
                                .scaleEffect(selectedTab == 2 ? 1.0 : 0.0)
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTab)
                        }
                    }
                    .scaleEffect(selectedTab == 2 ? 1.05 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTab)
                }
                .padding(.horizontal, 45)
                .frame(height: bottomBarHeight)
                .background(
                    // Custom rounded corners - only round the top left and right
                    RoundedCorners(radius: 24, corners: [.topLeft, .topRight])
                        .fill(Color.white)
                )
                .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: -2)
            }
            .padding(.bottom, -32)
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .ignoresSafeArea(edges: .bottom)
        }
        .background(Color.white)
        
        // MARK: - Sheet Presentations
        // We use a single sheet modifier with an enum to manage multiple sheet types
        // This is cleaner than having multiple separate sheet modifiers
        .sheet(item: $activeSheet) { item in
            switch item {
            case .logCalories:
                LogCaloriesView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            case .meals:
                MealsView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            case .profile:
                ProfileView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: activeSheet)
    }
}

// MARK: - Preview
// This allows us to see the view in Xcode's canvas without running the full app
#Preview {
    HomeView()
}


