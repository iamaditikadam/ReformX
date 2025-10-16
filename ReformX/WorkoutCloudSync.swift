//
//  WorkoutCloudSync.swift
//  ReformX
//
//  Authors: Sumit Sharma, Aditi Kadam
//  Description: Minimal Firestore sync layer for workout plans and progress.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

/// Cloud synchronization for workout plans using Firestore.
final class WorkoutCloudSync {
    private let db = Firestore.firestore()

    /// Saves (upserts) a workout and its exercises to Firestore.
    /// - Parameters:
    ///   - uid: Firebase Auth user identifier.
    ///   - workout: Workout response meta.
    ///   - exercises: Exercises with completion state.
    func saveWorkout(uid: String, workout: WorkoutResponse, exercises: [WorkoutExercise]) async throws {
        let ref = db.collection("users").document(uid)
            .collection("workouts").document(workout.workoutId)

        let createdDate = ISO8601DateFormatter().date(from: workout.createdAt) ?? Date()

        let payload: [String: Any] = [
            "workoutType": workout.workoutType,
            "createdAt": Timestamp(date: createdDate),
            "updatedAt": Timestamp(date: Date()),
            "exercises": exercises.map { [
                "id": $0.id,
                "name": $0.name,
                "sets": $0.sets,
                "reps": $0.reps,
                "isCompleted": $0.isCompleted
            ] }
        ]

        try await ref.setData(payload, merge: true)
    }

    /// Loads a workout and exercises by id.
    func loadWorkout(uid: String, workoutId: String) async throws -> (WorkoutResponse, [WorkoutExercise])? {
        let ref = db.collection("users").document(uid)
            .collection("workouts").document(workoutId)
        let snap = try await ref.getDocument()
        guard let data = snap.data() else { return nil }

        let workoutType = data["workoutType"] as? String ?? "Push"
        let createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
        let exercises: [WorkoutExercise] = (data["exercises"] as? [[String: Any]] ?? []).compactMap { d in
            guard let id = d["id"] as? String,
                  let name = d["name"] as? String,
                  let sets = d["sets"] as? Int,
                  let reps = d["reps"] as? Int else { return nil }
            return WorkoutExercise(id: id, name: name, sets: sets, reps: reps, isCompleted: d["isCompleted"] as? Bool ?? false)
        }

        let formatter = ISO8601DateFormatter()
        let response = WorkoutResponse(
            workoutId: snap.documentID,
            workoutType: workoutType,
            exercises: exercises,
            createdAt: formatter.string(from: createdAt)
        )
        return (response, exercises)
    }

    /// Returns the most recently updated workout for a user.
    func loadLatestWorkout(uid: String) async throws -> (WorkoutResponse, [WorkoutExercise])? {
        let col = db.collection("users").document(uid).collection("workouts")
        let snap = try await col.order(by: "updatedAt", descending: true).limit(to: 1).getDocuments()
        guard let doc = snap.documents.first else { return nil }
        return try await loadWorkout(uid: uid, workoutId: doc.documentID)
    }
}


