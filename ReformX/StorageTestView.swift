//
//  StorageTestView.swift
//  ReformX
//
//  Created by Assistant on 9/10/2025.
//  Test view to verify local storage functionality
//

import SwiftUI

struct StorageTestView: View {
    @StateObject private var storageManager = LocalStorageManager.shared
    @State private var mealPlanCount = 0
    @State private var workoutPlanCount = 0
    @State private var currentMealPlan: MealPlanResponse?
    @State private var currentWorkoutPlan: WorkoutWithState?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Local Storage Test")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding()
                
                // Current Storage Status
                VStack(alignment: .leading, spacing: 12) {
                    Text("Storage Status")
                        .font(.headline)
                        .fontWeight(.bold)
                    
                    HStack {
                        Text("Saved Meal Plans:")
                        Spacer()
                        Text("\(mealPlanCount)")
                            .foregroundColor(.blue)
                    }
                    
                    HStack {
                        Text("Saved Workout Plans:")
                        Spacer()
                        Text("\(workoutPlanCount)")
                            .foregroundColor(.blue)
                    }
                    
                    Divider()
                    
                    if let mealPlan = currentMealPlan {
                        VStack(alignment: .leading) {
                            Text("Current Meal Plan:")
                                .fontWeight(.semibold)
                            Text("ID: \(mealPlan.planId ?? "unknown")")
                                .font(.caption)
                            Text("Meals: \(mealPlan.meals.count)")
                                .font(.caption)
                            Text("Generated: \(mealPlan.generatedAt)")
                                .font(.caption)
                        }
                        .padding()
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(8)
                    }
                    
                    if let workout = currentWorkoutPlan {
                        VStack(alignment: .leading) {
                            Text("Current Workout Plan:")
                                .fontWeight(.semibold)
                            Text("Type: \(workout.workout.workoutType)")
                                .font(.caption)
                            Text("Exercises: \(workout.exercises.count)")
                                .font(.caption)
                            let completedCount = workout.exercises.filter { $0.isCompleted }.count
                            Text("Completed: \(completedCount)/\(workout.exercises.count)")
                                .font(.caption)
                            Text("Saved: \(workout.savedAt)")
                                .font(.caption)
                        }
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                
                // Action Buttons
                VStack(spacing: 12) {
                    Button("Refresh Storage Status") {
                        refreshStorageStatus()
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button("Clear All Data") {
                        clearAllData()
                    }
                    .buttonStyle(.bordered)
                    .foregroundColor(.red)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Storage Test")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                refreshStorageStatus()
            }
        }
    }
    
    private func refreshStorageStatus() {
        // Get saved plans count
        let savedMealPlans = storageManager.getSavedMealPlans()
        let savedWorkoutPlans = storageManager.getSavedWorkoutPlans()
        
        mealPlanCount = savedMealPlans.count
        workoutPlanCount = savedWorkoutPlans.count
        
        // Get current plans
        currentMealPlan = storageManager.getCurrentMealPlan()
        currentWorkoutPlan = storageManager.getCurrentWorkoutPlan()
        
        print("📊 Storage Status Updated:")
        print("📊 Meal Plans: \(mealPlanCount)")
        print("📊 Workout Plans: \(workoutPlanCount)")
    }
    
    private func clearAllData() {
        storageManager.clearAllData()
        refreshStorageStatus()
        print("🗑️ All storage data cleared")
    }
}

#Preview {
    StorageTestView()
}
