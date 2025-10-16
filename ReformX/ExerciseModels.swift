//
//  ExerciseModels.swift
//  ReformX
//
//  Created by ReformX Team
//  Data models for Exercise Recommender API integration
//

import Foundation

// MARK: - Request Models
struct UserExerciseProfile: Codable {
    let goal: String // e.g., "lose weight", "build muscle", "maintain fitness", "improve endurance"
    let activityLevel: String // e.g., "beginner", "intermediate", "advanced"
    let weight: Double // in kg
    let age: Int // in years
    let completionHistory: [CompletionDay] // Array of past workout completion
}

struct CompletionDay: Codable {
    let date: String // YYYY-MM-DD
    let completed: Bool
}

// MARK: - Response Models
struct ExercisePlanResponse: Codable {
    let planId: String
    let generatedAt: String
    let workout: Workout
    let motivationalMessage: String
    let streakCount: Int
    let difficultyLevel: String // e.g., "Easy", "Medium", "Hard"
    let estimatedCaloriesBurned: Int
}

struct Workout: Codable {
    let workoutType: String // e.g., "Strength-Focused", "Cardio Blast"
    let duration: Int // in minutes
    let exercises: [Exercise]
}

struct Exercise: Codable, Identifiable {
    var id = UUID() // For SwiftUI ForEach
    let name: String
    let sets: Int?
    let reps: Int?
    let duration: Int? // in seconds
    let caloriesPerMinute: Int // estimated calories burned per minute for this exercise
    let difficulty: Int // 1-4 (Easy, Medium, Hard, Very Hard)
    let estimatedCalories: Int // total estimated calories for this exercise

    var displayText: String {
        if let sets = sets, let reps = reps {
            return "\(sets) sets × \(reps) reps"
        } else if let duration = duration {
            return "\(duration) seconds"
        } else {
            return "Custom"
        }
    }

    var difficultyText: String {
        switch difficulty {
        case 1: return "Easy"
        case 2: return "Medium"
        case 3: return "Hard"
        case 4: return "Very Hard"
        default: return "Unknown"
        }
    }
}

// MARK: - Exercise Plan Service
class ExercisePlanService: ObservableObject {
    private let apiBaseURL = "https://qszvjw8gxd.execute-api.us-east-1.amazonaws.com/prod"

    func generateExercisePlan(userProfile: UserExerciseProfile) async throws -> ExercisePlanResponse {
        guard let url = URL(string: "\(apiBaseURL)/exercise-recommender") else {
            throw ExercisePlanError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        request.httpBody = try encoder.encode(["userProfile": userProfile])

        print("🏋️ ExercisePlanService: Making API call to \(url)")
        print("🏋️ ExercisePlanService: Request Body: \(String(data: request.httpBody!, encoding: .utf8) ?? "N/A")")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
            let responseBody = String(data: data, encoding: .utf8) ?? "N/A"
            print("🏋️ ExercisePlanService: API Error Response (\(statusCode)): \(responseBody)")
            throw ExercisePlanError.apiError(statusCode: statusCode, message: responseBody)
        }

        let decoder = JSONDecoder()
        let exercisePlan = try decoder.decode(ExercisePlanResponse.self, from: data)
        print("🏋️ ExercisePlanService: API Response (\(httpResponse.statusCode)): \(String(data: data, encoding: .utf8) ?? "N/A")")
        print("🏋️ ExercisePlanService: Parsed \(exercisePlan.workout.exercises.count) exercises: \(exercisePlan.workout.exercises.map { $0.name })")
        return exercisePlan
    }

    // Mock data for testing without API
    func generateMockExercisePlan() -> ExercisePlanResponse {
        return ExercisePlanResponse(
            planId: "mock_exercise_123",
            generatedAt: ISO8601DateFormatter().string(from: Date()),
            workout: Workout(
                workoutType: "Full Body Blast",
                duration: 30,
                exercises: [
                    Exercise(name: "Push Ups", sets: 3, reps: 12, duration: nil, caloriesPerMinute: 7, difficulty: 3, estimatedCalories: 15),
                    Exercise(name: "Squats", sets: 3, reps: 15, duration: nil, caloriesPerMinute: 8, difficulty: 2, estimatedCalories: 18),
                    Exercise(name: "Plank", sets: 3, reps: nil, duration: 30, caloriesPerMinute: 6, difficulty: 3, estimatedCalories: 12),
                    Exercise(name: "Jumping Jacks", sets: nil, reps: nil, duration: 60, caloriesPerMinute: 8, difficulty: 2, estimatedCalories: 8)
                ]
            ),
            motivationalMessage: "Great start! Keep pushing!",
            streakCount: 5,
            difficultyLevel: "Medium",
            estimatedCaloriesBurned: 60
        )
    }
}

enum ExercisePlanError: LocalizedError {
    case invalidURL
    case apiError(statusCode: Int, message: String)
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The exercise API URL is invalid."
        case .apiError(let statusCode, let message):
            return "Exercise API Error (\(statusCode)): \(message)"
        case .decodingError(let error):
            return "Failed to decode exercise plan: \(error.localizedDescription)"
        }
    }
}
