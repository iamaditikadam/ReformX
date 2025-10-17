//
//  WorkoutModels.swift
//  ReformX
//
//  Authors: Sumit Sharma, Aditi Kadam
//  Description: Data models for workout generation and progress tracking
//

import Foundation

// MARK: - Workout Request Models

/// Request payload sent to the workout generator API.
///
/// This structure contains the parameters needed to generate a personalized workout plan.
/// The workout generator creates exercise routines based on the specified workout type.
///
/// ## Supported Workout Types
/// - **Push**: Chest, shoulders, and triceps exercises
/// - **Pull**: Back and biceps exercises  
/// - **Legs**: Lower body and leg exercises
///
/// ## Usage
/// ```swift
/// let request = WorkoutRequest(workoutType: "Push")
/// ```
///
/// - Note: Workout type is case-sensitive and must match exactly.
/// - Important: The API will return an error for unsupported workout types.
struct WorkoutRequest: Codable {
    let workoutType: String // "Push", "Pull", "Legs"
}

// MARK: - Workout Response Models
/// Response payload returned by the workout generator API.

struct WorkoutResponse: Codable {
    let workoutId: String
    let workoutType: String
    let exercises: [WorkoutExercise]
    let createdAt: String
}

/// A single exercise in a workout with sets, reps, and completion tracking.
///
/// This structure represents an individual exercise within a workout routine.
/// It includes the exercise details and tracks whether the user has completed it.
///
/// ## Key Properties
/// - **id**: Unique identifier for the exercise
/// - **name**: Display name of the exercise
/// - **sets**: Number of sets to perform
/// - **reps**: Number of repetitions per set
/// - **isCompleted**: Whether the user has completed this exercise
///
/// ## Usage
/// ```swift
/// let exercise = WorkoutExercise(
///     id: "ex_001",
///     name: "Push-ups",
///     sets: 3,
///     reps: 15,
///     isCompleted: false
/// )
/// ```
///
/// - Note: The `isCompleted` property defaults to `false` and is updated as the user progresses.
/// - Important: This struct implements `Identifiable` for SwiftUI list rendering.
struct WorkoutExercise: Codable, Identifiable {
    let id: String
    let name: String
    let sets: Int
    let reps: Int
    var isCompleted: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case id, name, sets, reps, isCompleted
    }

    /// Ensures backward compatibility when decoding responses that don't
    /// include the optional `isCompleted` field.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        sets = try container.decode(Int.self, forKey: .sets)
        reps = try container.decode(Int.self, forKey: .reps)
        isCompleted = try container.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
    }

    init(id: String, name: String, sets: Int, reps: Int, isCompleted: Bool = false) {
        self.id = id
        self.name = name
        self.sets = sets
        self.reps = reps
        self.isCompleted = isCompleted
    }
}

// MARK: - Workout Service

class WorkoutService: ObservableObject {
    private let apiBaseURL = ConfigManager.AWSConfig.apiBaseURL
    
    func generateWorkout(request: WorkoutRequest) async throws -> WorkoutResponse {
        guard let url = URL(string: "\(apiBaseURL)/workout-generator") else {
            throw WorkoutError.invalidURL
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // No authentication required - API Gateway is configured with authorization = "NONE"
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        urlRequest.httpBody = try encoder.encode(request)
        
        print("🏋️ WorkoutService: Making API call to \(url)")
        print("🏋️ WorkoutService: Request Body: \(String(data: urlRequest.httpBody!, encoding: .utf8) ?? "N/A")")
        
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
            let responseBody = String(data: data, encoding: .utf8) ?? "N/A"
            print("🏋️ WorkoutService: API Error Response (\(statusCode)): \(responseBody)")
            throw WorkoutError.apiError(statusCode: statusCode, message: responseBody)
        }
        
        let decoder = JSONDecoder()
        let workout = try decoder.decode(WorkoutResponse.self, from: data)
        print("🏋️ WorkoutService: API Response (\(httpResponse.statusCode)): \(String(data: data, encoding: .utf8) ?? "N/A")")
        print("🏋️ WorkoutService: Parsed \(workout.exercises.count) exercises")
        return workout
    }
}

// MARK: - Workout Errors

enum WorkoutError: Error, LocalizedError {
    case invalidURL
    case apiError(statusCode: Int, message: String)
    case decodingError
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .apiError(let statusCode, let message):
            return "API Error (\(statusCode)): \(message)"
        case .decodingError:
            return "Failed to decode response"
        case .networkError:
            return "Network connection error"
        }
    }
}

// MARK: - Extensions for Display

extension WorkoutExercise {
    var displayText: String {
        return "\(sets) sets × \(reps) reps"
    }
}
