//
//  WorkoutView.swift
//  ReformX
//
//  Simple workout view with Push/Pull/Legs selection and exercise generation
//

import SwiftUI
import FirebaseAuth

private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573) // #FB6F92

struct WorkoutView: View {
    @StateObject private var workoutService = WorkoutService()
    @StateObject private var storageManager = LocalStorageManager.shared
    @State private var selectedWorkoutType: String = "Push"
    @State private var generatedWorkout: WorkoutResponse?
    @State private var exercises: [WorkoutExercise] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    private let workoutTypes = ["Push", "Pull", "Legs"]
    
    // Initialize with loaded data
    init() {
        // Initialize and attempt to load any existing workout from storage
        // Load existing workout data immediately
        if let savedWorkout = LocalStorageManager.shared.getCurrentWorkoutPlan() {
            _selectedWorkoutType = State(initialValue: savedWorkout.workout.workoutType)
            _generatedWorkout = State(initialValue: savedWorkout.workout)
            _exercises = State(initialValue: savedWorkout.exercises)
        } else {
            // No existing workout
        }
    }
    
    // Computed property to sort exercises (incomplete first, completed at bottom)
    private var sortedExercises: [WorkoutExercise] {
        exercises.sorted { first, second in
            if first.isCompleted != second.isCompleted {
                return !first.isCompleted // Incomplete exercises first
            }
            return false // Maintain original order for exercises with same completion status
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Workout Generator")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                        
                        Text("Generate your personalized workout routine")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Workout Configuration Card
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Choose Your Workout")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                        
                        // Workout Type Selection
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Workout Type")
                                .font(.headline)
                                .foregroundColor(.black)
                            
                            HStack(spacing: 12) {
                                ForEach(workoutTypes, id: \.self) { type in
                                    WorkoutTypeButton(
                                        title: type,
                                        isSelected: selectedWorkoutType == type,
                                        action: { selectedWorkoutType = type }
                                    )
                                }
                            }
                        }
                        
                        
                        // Generate Button
                        Button(action: generateWorkout) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                        .foregroundColor(.white)
                                } else {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 18, weight: .bold))
                                }
                                
                                Text(isLoading ? "Generating..." : "Generate Workout")
                                    .font(.headline)
                                    .fontWeight(.bold)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(accentPink)
                            .cornerRadius(12)
                        }
                        .disabled(isLoading)
                        .padding(.top, 10)
                    }
                    .padding(20)
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: accentPink.opacity(0.1), radius: 8, x: 0, y: 4)
                    .padding(.horizontal, 20)
                    
                    // Generated Workout Results
                    if let workout = generatedWorkout, !exercises.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Your \(workout.workoutType) Workout")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.black)

                            // Progress
                            let completed = exercises.filter { $0.isCompleted }.count
                            let total = exercises.count
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("\(completed) of \(total) completed")
                                .font(.subheadline)
                                        .foregroundColor(.gray)
                                    Spacer()
                                    Button("Reset Progress") {
                                        withAnimation(.easeInOut) {
                                            resetWorkoutProgress()
                                        }
                                    }
                                    .font(.caption)
                                    .foregroundColor(accentPink)
                                }
                                ProgressView(value: total == 0 ? 0 : Double(completed) / Double(total))
                                    .tint(accentPink)
                            }

                            // Exercises List
                            VStack(spacing: 12) {
                                ForEach(Array(sortedExercises.enumerated()), id: \.element.id) { index, exercise in
                                    SwipeableExerciseRow(
                                        exercise: exercise,
                                        index: index + 1,
                                        onComplete: { completedExercise in
                                            // Exercise completion callback
                                            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                                markExerciseCompleted(completedExercise)
                                            }
                                        }
                                    )
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: accentPink.opacity(0.1), radius: 8, x: 0, y: 4)
                        .padding(.horizontal, 20)
                    }
                    
                    // Error Message
                    if let errorMessage = errorMessage {
                    VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 40))
                                .foregroundColor(.orange)
                            
                            Text("Failed to generate workout")
                                .font(.headline)
                                .foregroundColor(.black)
                            
                            Text(errorMessage)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                            
                            Button("Try Again") {
                                generateWorkout()
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(accentPink)
                            .cornerRadius(8)
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: accentPink.opacity(0.1), radius: 8, x: 0, y: 4)
                        .padding(.horizontal, 20)
                    }
                    
                    Spacer(minLength: 100) // Space for bottom navigation
                }
            }
            .background(Color.gray.opacity(0.05))
            .navigationTitle("Workouts")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                // If local is empty, try to pull latest from cloud
                if (generatedWorkout == nil || exercises.isEmpty), let uid = Auth.auth().currentUser?.uid {
                    Task {
                        if let (cloudWorkout, cloudExercises) = try? await WorkoutCloudSync().loadLatestWorkout(uid: uid) {
                            await MainActor.run {
                                self.generatedWorkout = cloudWorkout
                                self.exercises = cloudExercises
                                self.selectedWorkoutType = cloudWorkout.workoutType
                                // Mirror to local storage too
                                self.storageManager.saveWorkoutPlan(cloudWorkout, exercises: cloudExercises)
                            }
                        }
                    }
                }
            }
            .onDisappear {
                // Persist progress when leaving the sheet
                if let workout = generatedWorkout, !exercises.isEmpty {
                    storageManager.saveWorkoutPlan(workout, exercises: exercises)
                    if let uid = Auth.auth().currentUser?.uid {
                        Task { try? await WorkoutCloudSync().saveWorkout(uid: uid, workout: workout, exercises: exercises) }
                    }
                }
            }
        }
    }
    
    private func generateWorkout() {
        isLoading = true
        errorMessage = nil
        generatedWorkout = nil
        
        Task {
            do {
                let request = WorkoutRequest(
                    workoutType: selectedWorkoutType
                )
                
                let workout = try await workoutService.generateWorkout(request: request)
                
                await MainActor.run {
                    self.generatedWorkout = workout
                    self.exercises = workout.exercises
                    self.isLoading = false
                    self.errorMessage = nil
                    
                    // Save to local storage
                    self.storageManager.saveWorkoutPlan(workout, exercises: workout.exercises)
                }
                if let uid = Auth.auth().currentUser?.uid {
                    Task { try? await WorkoutCloudSync().saveWorkout(uid: uid, workout: workout, exercises: workout.exercises) }
                }
                
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    // Function to mark an exercise as completed
    private func markExerciseCompleted(_ exercise: WorkoutExercise) {
        if let index = exercises.firstIndex(where: { $0.id == exercise.id }) {
            exercises[index].isCompleted = true
            
            // Save updated state to storage
            if let workout = generatedWorkout {
                storageManager.saveWorkoutPlan(workout, exercises: exercises)
                if let uid = Auth.auth().currentUser?.uid {
                    Task { try? await WorkoutCloudSync().saveWorkout(uid: uid, workout: workout, exercises: exercises) }
                }
            }
        }
    }
    
    // Function to reset all progress
    private func resetWorkoutProgress() {
        for idx in exercises.indices { exercises[idx].isCompleted = false }
        if let workout = generatedWorkout {
            storageManager.saveWorkoutPlan(workout, exercises: exercises)
            if let uid = Auth.auth().currentUser?.uid {
                Task { try? await WorkoutCloudSync().saveWorkout(uid: uid, workout: workout, exercises: exercises) }
            }
        }
    }

    // Function to load existing workout from storage
    private func loadExistingWorkout() {
        // Attempt to load existing workout from storage
        if let savedWorkout = storageManager.getCurrentWorkoutPlan() {
            generatedWorkout = savedWorkout.workout
            exercises = savedWorkout.exercises
            selectedWorkoutType = savedWorkout.workout.workoutType
            // Loaded existing workout
        } else {
            // No saved workout found
        }
    }
}

// MARK: - Supporting Views

private struct WorkoutTypeButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(isSelected ? .white : .black)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isSelected ? accentPink : Color.gray.opacity(0.1))
                )
        }
    }
}

private struct DifficultyButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : .black)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(isSelected ? accentPink : Color.gray.opacity(0.1))
                )
        }
    }
}


private struct ExerciseRow: View {
    let exercise: WorkoutExercise
    let index: Int
    
    var body: some View {
        HStack(spacing: 12) {
            // Exercise number
            Text("\(index)")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(accentPink)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(exercise.displayText)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

private struct SwipeableExerciseRow: View {
    let exercise: WorkoutExercise
    let index: Int
    let onComplete: (WorkoutExercise) -> Void
    
    @State private var dragOffset: CGFloat = 0
    @State private var isCompleted: Bool = false
    
    private let threshold: CGFloat = 100 // Minimum drag distance to trigger completion
    
    var body: some View {
        HStack(spacing: 12) {
            // Exercise number
            Text("\(index)")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(isCompleted ? Color.gray : accentPink)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isCompleted ? .gray : .black)
                    .strikethrough(isCompleted, color: .gray)
                
                Text(exercise.displayText)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            // Completion indicator
            if isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.green)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
        .offset(x: dragOffset)
        .scaleEffect(isCompleted ? 0.95 : 1.0)
        .opacity(isCompleted ? 0.7 : 1.0)
        .gesture(
            DragGesture()
                .onChanged { gesture in
                    // Only allow rightward swipes and prevent if already completed
                    if !isCompleted && gesture.translation.width > 0 {
                        dragOffset = min(gesture.translation.width, threshold + 50)
                    }
                }
                .onEnded { gesture in
                    // gesture ended
                    if !isCompleted && gesture.translation.width > threshold {
                        // trigger completion
                        // Complete the exercise
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            isCompleted = true
                            dragOffset = 0
                        }
                        onComplete(exercise)
                    } else {
                        // reset position
                        // Reset position
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            dragOffset = 0
                        }
                    }
                }
        )
        .onAppear {
            isCompleted = exercise.isCompleted
        }
    }
}

#Preview {
    WorkoutView()
}
