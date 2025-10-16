//
//  WorkoutView.swift
//  ReformX
//
//  This view displays the daily workout routine with animated exercise items.
//  It shows a list of exercises with descriptions and allows users to return
//  to the home screen. The exercises are animated in with staggered timing.
//

import SwiftUI

private let accentPinkColor = Color(red: 0.984, green: 0.435, blue: 0.573)

// MARK: - Exercise Row Component
// Displays individual exercise items with animated appearance
// Each row shows the exercise icon, title, and details with smooth animations
private struct ExerciseRow: View {
    let item: ExerciseItem
    let index: Int
    @State private var isAnimated = false
    
    var body: some View {
        HStack(spacing: 8) {
            // Exercise icon with circular background and shadow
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
                .scaleEffect(isAnimated ? 1.0 : 0.8)
                .opacity(isAnimated ? 1.0 : 0.0)
                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(index) * 0.1), value: isAnimated)
            
            // Exercise title and details with staggered text animation
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.black)
                    .offset(x: isAnimated ? 0 : -20)
                    .opacity(isAnimated ? 1.0 : 0.0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(index) * 0.1 + 0.1), value: isAnimated)
                
                Text(item.detail)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.black.opacity(0.6))
                    .offset(x: isAnimated ? 0 : -20)
                    .opacity(isAnimated ? 1.0 : 0.0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(index) * 0.1 + 0.2), value: isAnimated)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
        )
        .shadow(color: accentPinkColor.opacity(0.22), radius: 16, x: 0, y: 8)
        .scaleEffect(isAnimated ? 1.0 : 0.95)
        .opacity(isAnimated ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(index) * 0.1), value: isAnimated)
        .onAppear {
            withAnimation {
                isAnimated = true
            }
        }
    }
}

// MARK: - Main Workout View
// This view displays the daily workout routine with smooth animations
// Now integrated with Lambda API for dynamic exercise recommendations
struct WorkoutView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isHeaderAnimated = false
    @State private var exercisePlan: ExercisePlanResponse?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @StateObject private var exerciseService = ExercisePlanService()
    @StateObject private var authManager = AuthenticationManager.shared
    
    // Fallback exercises for when API fails
    private let fallbackExercises: [ExerciseItem] = [
        ExerciseItem(title: "Push Ups", systemImage: "figure.strengthtraining.traditional", detail: "3 sets × 12 reps"),
        ExerciseItem(title: "Bench Press", systemImage: "dumbbell", detail: "4 sets × 8–10 reps"),
        ExerciseItem(title: "Incline Press", systemImage: "arrow.up.right.circle", detail: "3 sets × 10–12 reps"),
        ExerciseItem(title: "Shoulder Press", systemImage: "figure.strengthtraining.functional", detail: "4 sets × 8–10 reps")
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // MARK: - Animated Header Section
                    // Title and subtitle with smooth entrance animations
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Today's Workout")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                            .offset(y: isHeaderAnimated ? 0 : 30)
                            .opacity(isHeaderAnimated ? 1.0 : 0.0)
                            .animation(.spring(response: 0.8, dampingFraction: 0.8), value: isHeaderAnimated)
                        
                        Text(exercisePlan?.workout.workoutType ?? "Chest and Shoulders Focus")
                            .font(.title2)
                            .foregroundColor(.black.opacity(0.7))
                            .offset(y: isHeaderAnimated ? 0 : 30)
                            .opacity(isHeaderAnimated ? 1.0 : 0.0)
                            .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.2), value: isHeaderAnimated)
                        
                        // Workout details from API
                        if let plan = exercisePlan {
                            HStack(spacing: 16) {
                                Text("\(plan.workout.duration) min")
                                    .font(.subheadline)
                                    .foregroundColor(.black.opacity(0.6))
                                
                                Text("\(plan.estimatedCaloriesBurned) cal")
                                    .font(.subheadline)
                                    .foregroundColor(.black.opacity(0.6))
                                
                                Text(plan.difficultyLevel)
                                    .font(.subheadline)
                                    .foregroundColor(.black.opacity(0.6))
                            }
                            .offset(y: isHeaderAnimated ? 0 : 30)
                            .opacity(isHeaderAnimated ? 1.0 : 0.0)
                            .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.3), value: isHeaderAnimated)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    // MARK: - Loading State
                    if isLoading {
                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.2)
                            Text("Loading your personalized workout...")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    }
                    // MARK: - Error State
                    else if let errorMessage = errorMessage {
                        VStack(spacing: 16) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 40))
                                .foregroundColor(.orange)
                            Text("Failed to load workout")
                                .font(.headline)
                                .foregroundColor(.black)
                            Text(errorMessage)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    }
                    // MARK: - Exercise List with Staggered Animations
                    else {
                        VStack(spacing: 12) {
                            if let plan = exercisePlan {
                                ForEach(Array(plan.workout.exercises.enumerated()), id: \.element.id) { index, exercise in
                                    APIExerciseRow(exercise: exercise, index: index)
                                        .padding(.horizontal)
                                }
                            } else {
                                // Fallback to hardcoded exercises
                                ForEach(Array(fallbackExercises.enumerated()), id: \.offset) { index, item in
                                    ExerciseRow(item: item, index: index)
                                        .padding(.horizontal)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Back to Home") {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            dismiss()
                        }
                    }
                    .foregroundColor(.black)
                    .scaleEffect(isHeaderAnimated ? 1.0 : 0.8)
                    .opacity(isHeaderAnimated ? 1.0 : 0.0)
                    .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.4), value: isHeaderAnimated)
                }
            }
            .onAppear {
                // MARK: - Animation Trigger
                // Start the header animation sequence when the view appears
                withAnimation {
                    isHeaderAnimated = true
                }
                // Load exercise plan from API
                loadExercisePlan()
            }
        }
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        ))
    }
    
    // MARK: - API Exercise Row Component
    private struct APIExerciseRow: View {
        let exercise: Exercise
        let index: Int
        @State private var isAnimated = false
        
        var body: some View {
            HStack(spacing: 8) {
                // Exercise icon with circular background and shadow
                Image(systemName: "figure.strengthtraining.traditional")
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
                    .scaleEffect(isAnimated ? 1.0 : 0.8)
                    .opacity(isAnimated ? 1.0 : 0.0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(index) * 0.1), value: isAnimated)
                
                // Exercise title and details with staggered text animation
                VStack(alignment: .leading, spacing: 2) {
                    Text(exercise.name)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.black)
                        .offset(x: isAnimated ? 0 : -20)
                        .opacity(isAnimated ? 1.0 : 0.0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(index) * 0.1 + 0.1), value: isAnimated)
                    
                    Text(exercise.displayText)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.black.opacity(0.6))
                        .offset(x: isAnimated ? 0 : -20)
                        .opacity(isAnimated ? 1.0 : 0.0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(index) * 0.1 + 0.2), value: isAnimated)
                }
                
                Spacer()
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
            )
            .shadow(color: accentPinkColor.opacity(0.22), radius: 16, x: 0, y: 8)
            .scaleEffect(isAnimated ? 1.0 : 0.95)
            .opacity(isAnimated ? 1.0 : 0.0)
            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(index) * 0.1), value: isAnimated)
            .onAppear {
                withAnimation {
                    isAnimated = true
                }
            }
        }
    }
    
    // MARK: - Private Methods
    private func loadExercisePlan() {
        Task {
            do {
                // Get the current user's data for personalized workout
                guard let user = authManager.currentUser else {
                    print("🏋️ WorkoutView: No authenticated user found")
                    await MainActor.run {
                        self.errorMessage = "Please log in to get personalized workouts"
                        self.isLoading = false
                    }
                    return
                }
                
                print("🏋️ WorkoutView: Loading exercise plan for user: \(user.id)")
                
                // Create user profile from actual user data
                let userProfile = createUserExerciseProfile(from: user)
                print("🏋️ WorkoutView: Created user profile: \(userProfile)")
                
                // Call the Lambda API
                let plan = try await exerciseService.generateExercisePlan(userProfile: userProfile)
                print("🏋️ WorkoutView: Received plan with \(plan.workout.exercises.count) exercises")
                
                // TEMPORARY: If API fails, use mock data for testing
                // let plan = exerciseService.generateMockExercisePlan()
                
                await MainActor.run {
                    self.exercisePlan = plan
                    self.isLoading = false
                    self.errorMessage = nil
                }
                
            } catch {
                print("🏋️ WorkoutView: Error loading exercise plan: \(error)")
                await MainActor.run {
                    self.errorMessage = "Failed to load workout: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    private func createUserExerciseProfile(from user: User) -> UserExerciseProfile {
        // Extract user data from Firebase User object
        // For now, we'll create a default profile - you can enhance this based on your user data structure
        return UserExerciseProfile(
            goal: user.goal ?? "improve_fitness",
            activityLevel: user.activityLevel ?? "moderate",
            weight: user.weightKg ?? 70.0,
            age: calculateAge(from: user.dob),
            completionHistory: []
        )
    }
    
    private func calculateAge(from dobString: String) -> Int {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let dob = formatter.date(from: dobString) else { return 25 } // Default age
        
        let calendar = Calendar.current
        let age = calendar.dateComponents([.year], from: dob, to: Date()).year ?? 25
        return age
    }
}

// MARK: - Preview
// Shows the view in Xcode's canvas for design review
#Preview {
    WorkoutView()
}


