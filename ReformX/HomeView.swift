//
//  HomeView.swift
//  ReformX
//
//  This is the main dashboard view that users see after completing setup.
//  It features a nutrition progress ring, daily tracking, and custom
//  bottom navigation with animated tab selection.
//

import SwiftUI
import Combine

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

// MARK: - Segmented Macro Progress Ring Component
// This creates a circular progress indicator with segmented colors showing macro breakdown
// Blue for carbs, Purple for protein, Orange for fats
struct NutritionRing: View {
    let progress: Double
    let caloriesGoal: Int
    let caloriesConsumed: Int
    let carbsCalories: Int
    let proteinCalories: Int
    let fatsCalories: Int
    
    // Calculate segment proportions
    private var carbsProportion: Double {
        guard caloriesConsumed > 0 else { return 0 }
        return Double(carbsCalories) / Double(caloriesConsumed)
    }
    
    private var proteinProportion: Double {
        guard caloriesConsumed > 0 else { return 0 }
        return Double(proteinCalories) / Double(caloriesConsumed)
    }
    
    private var fatsProportion: Double {
        guard caloriesConsumed > 0 else { return 0 }
        return Double(fatsCalories) / Double(caloriesConsumed)
    }
    
    // Calculate segment angles
    private var carbsAngle: Double {
        carbsProportion * progress * 360
    }
    
    private var proteinAngle: Double {
        proteinProportion * progress * 360
    }
    
    private var fatsAngle: Double {
        fatsProportion * progress * 360
    }
    
    var body: some View {
        ZStack {
            // Background circle (translucent gray)
            Circle()
                .stroke(Color.gray.opacity(0.15), lineWidth: 12)
                .frame(width: 120, height: 120)
            
            // Carbs segment (Blue)
            if carbsAngle > 0 {
                Circle()
                    .trim(from: 0, to: carbsAngle / 360)
                    .stroke(
                        Color.blue.opacity(0.8),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: carbsAngle)
            }
            
            // Protein segment (Purple)
            if proteinAngle > 0 {
                Circle()
                    .trim(from: carbsAngle / 360, to: (carbsAngle + proteinAngle) / 360)
                    .stroke(
                        Color.purple.opacity(0.8),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: proteinAngle)
            }
            
            // Fats segment (Orange)
            if fatsAngle > 0 {
                Circle()
                    .trim(from: (carbsAngle + proteinAngle) / 360, to: progress)
                    .stroke(
                        Color.orange.opacity(0.8),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: fatsAngle)
            }
            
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




// MARK: - Sheet Type Enum
enum SheetType: Identifiable, CaseIterable {
    case logCalories
    case meals
    case workout
    case profile
    
    var id: String {
        switch self {
        case .logCalories: return "logCalories"
        case .meals: return "meals"
        case .workout: return "workout"
        case .profile: return "profile"
        }
    }
}

// MARK: - Main Home View
// This is the central dashboard that shows nutrition progress and daily tracking
// Users can access calorie logging, meals, workouts, and profile from here
struct HomeView: View {
    // MARK: - State Management
    @StateObject private var authManager = AuthenticationManager.shared
    @StateObject private var dailyTrackingManager = DailyTrackingManager()
    @StateObject private var loggedFoodManager = LoggedFoodManager()
    @State private var activeSheet: SheetType?        // Controls which sheet is shown
    @State private var selectedTab: Int = 1           // Tracks which tab is selected for animations
    
    // MARK: - Constants & Data
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573) // #FB6F92
    
    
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
    
    // Get consumed calories from logged foods (more accurate)
    var caloriesConsumed: Int {
        return loggedFoodManager.getTotalCaloriesToday()
    }
    
    // Get remaining calories
    var remainingCalories: Int {
        dailyTrackingManager.getRemainingCaloriesToday()
    }
    
    // Calculate macro calories from logged foods
    var carbsCalories: Int {
        Int(loggedFoodManager.getTotalCarbsToday() * 4) // 4 calories per gram of carbs
    }
    
    var proteinCalories: Int {
        Int(loggedFoodManager.getTotalProteinToday() * 4) // 4 calories per gram of protein
    }
    
    var fatsCalories: Int {
        Int(loggedFoodManager.getTotalFatsToday() * 9) // 9 calories per gram of fat
    }
    
    // Get user's display name
    var userDisplayName: String {
        authManager.currentUser?.displayName ?? "User"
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
                        
                        // Profile button
                        Button(action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedTab = 2
                                activeSheet = .profile
                            }
                        }) {
                            Image(systemName: "person.crop.circle")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(selectedTab == 2 ? accentPink : .black)
                                .scaleEffect(selectedTab == 2 ? 1.1 : 1.0)
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTab)
                        }
                        .scaleEffect(selectedTab == 2 ? 1.05 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTab)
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

                        HStack(spacing: 16) {
                            // Left Container: Segmented Macro Ring
                            VStack(spacing: 12) {
                                Text("Today's Progress")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.gray)
                                
                                NutritionRing(
                                    progress: progress,
                                    caloriesGoal: caloriesGoal,
                                    caloriesConsumed: caloriesConsumed,
                                    carbsCalories: carbsCalories,
                                    proteinCalories: proteinCalories,
                                    fatsCalories: fatsCalories
                                )
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white)
                            )
                            .shadow(color: accentPink.opacity(0.2), radius: 14, x: 0, y: 8)
                            
                            // Right Container: Macro Breakdown
                            VStack(spacing: 12) {
                                Text("Macros Eaten")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.gray)
                                
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                                        Text("Carbs")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.blue)
                                        Text("\(Int(loggedFoodManager.getTotalCarbsToday()))g")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundColor(.black)
                                    }
                                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                                        Text("Protein")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.purple)
                                        Text("\(Int(loggedFoodManager.getTotalProteinToday()))g")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundColor(.black)
                                    }
                                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                                        Text("Fats")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.orange)
                                        Text("\(Int(loggedFoodManager.getTotalFatsToday()))g")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundColor(.black)
                                    }
                                }
                                .foregroundColor(.black)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white)
                            )
                            .shadow(color: accentPink.opacity(0.2), radius: 14, x: 0, y: 8)
                        }
                            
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
                    
                    // Logged Foods Section
                    if !loggedFoodManager.loggedFoods.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Today's Logged Foods")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.black)
                                .padding(.horizontal, 20)
                            
                            VStack(spacing: 12) {
                                ForEach(loggedFoodManager.loggedFoods.prefix(5)) { loggedFood in
                                    LoggedFoodRow(loggedFood: loggedFood, accentPink: accentPink)
                                        .onTapGesture {
                                            // Could add edit functionality here
                                        }
                                }
                                
                                if loggedFoodManager.loggedFoods.count > 5 {
                                    Text("+ \(loggedFoodManager.loggedFoods.count - 5) more foods")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.gray)
                                        .padding(.horizontal, 20)
                                }
                            }
                        }
                        .padding(.bottom, 20)
                    }
                    
                    // Space for bottom navigation
                    Spacer()
                        .frame(height: bottomBarHeight + 20)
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
                    
                    // Right: Workout button with animated selection state
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = 2
                            activeSheet = .workout
                        }
                    }) {
                        VStack(spacing: 4) {
                            Image(systemName: "figure.strengthtraining.traditional")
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
            .background(Color.white)
            // MARK: - Sheet Presentations
            // We use a single sheet modifier with an enum to manage multiple sheet types
            // This is cleaner than having multiple separate sheet modifiers
            .sheet(item: $activeSheet) { item in
            switch item {
            case .logCalories:
                LogCaloriesView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .onDisappear {
                        // Refresh logged foods when LogCaloriesView is dismissed
                        loggedFoodManager.loadLoggedFoods()
                        dailyTrackingManager.loadCurrentDay()
                    }
            case .meals:
                MealsView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            case .workout:
                WorkoutView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            case .profile:
                ProfileView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: activeSheet)
        .onAppear {
            // Refresh all data when user navigates to dashboard
            refreshDashboardData()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            // Refresh data when app becomes active (user returns from background)
            refreshDashboardData()
        }
    }
    
    // MARK: - Private Methods
    
    /// Refreshes all dashboard data from various sources
    private func refreshDashboardData() {
        print("🔄 HomeView: Refreshing dashboard data...")
        
        // Refresh logged foods
        loggedFoodManager.loadLoggedFoods()
        
        // Refresh daily tracking data
        dailyTrackingManager.loadCurrentDay()
        
        // Refresh user authentication data
        authManager.refreshUserData()
        
        print("✅ HomeView: Dashboard data refresh initiated")
    }
    
}

// MARK: - Logged Food Row Component
struct LoggedFoodRow: View {
    let loggedFood: LoggedFood
    let accentPink: Color
    
    var body: some View {
        HStack(spacing: 12) {
            // Food icon
            Image(systemName: "fork.knife")
                .font(.system(size: 16))
                .foregroundColor(accentPink)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(accentPink.opacity(0.1))
                )
            
            // Food details
            VStack(alignment: .leading, spacing: 4) {
                Text(loggedFood.usdaFood.description)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.black)
                    .lineLimit(1)
                
                Text("\(loggedFood.servingSize, specifier: "%.0f")g • \(loggedFood.calories) kcal")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            // Time
            Text(timeString(from: loggedFood.loggedAt))
                .font(.system(size: 12))
                .foregroundColor(.gray)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
        .padding(.horizontal, 20)
    }
    
    private func timeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Preview
// This allows us to see the view in Xcode's canvas without running the full app
#Preview {
    HomeView()
}


