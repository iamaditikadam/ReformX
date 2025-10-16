//
//  WorkoutModels.swift
//  ReformX
//
//  Authors: Sumit Sharma, Aditi Kadam
//  Description: Strongly-typed workout request/response models and domain
//  types used by the workout generator and progress tracking features.
//

import Foundation

// MARK: - Workout Request Models
/// Request payload sent to the workout generator API.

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

/// A single exercise in a workout, with sets/reps and completion state.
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
    private let apiBaseURL = "https://qszvjw8gxd.execute-api.us-east-1.amazonaws.com/prod"
    
    func generateWorkout(request: WorkoutRequest) async throws -> WorkoutResponse {
        guard let url = URL(string: "\(apiBaseURL)/workout-generator") else {
            throw WorkoutError.invalidURL
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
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
