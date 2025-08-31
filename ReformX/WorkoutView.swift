//
//  WorkoutView.swift
//  ReformX
//

import SwiftUI

private struct WorkoutExercise: Identifiable {
    let id = UUID()
    let title: String
    let systemImage: String
    let detail: String
}

private struct WorkoutRow: View {
    let item: WorkoutExercise
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: item.systemImage)
                .resizable()
                .scaledToFit()
                .frame(width: 28, height: 28)
                .foregroundColor(.black)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12).fill(Color.white)
                )
                .shadow(color: .black.opacity(0.1), radius: 6, x: 0, y: 3)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                Text(item.detail)
                    .font(.system(size: 14))
                    .foregroundColor(.black.opacity(0.6))
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
        .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
    }
}

struct WorkoutView: View {
    private let todaysExercises: [WorkoutExercise] = [
        WorkoutExercise(title: "Push Ups", systemImage: "figure.strengthtraining.traditional", detail: "3 sets × 12 reps"),
        WorkoutExercise(title: "Bench Press", systemImage: "dumbbell", detail: "4 sets × 8–10 reps"),
        WorkoutExercise(title: "Incline Press", systemImage: "arrow.up.right.circle", detail: "3 sets × 10–12 reps"),
        WorkoutExercise(title: "Shoulder Press", systemImage: "figure.strengthtraining.functional", detail: "4 sets × 8–10 reps")
    ]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Today's Workout")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 16)
                
                VStack(spacing: 12) {
                    ForEach(todaysExercises) { ex in
                        WorkoutRow(item: ex)
                    }
                }
                
                NavigationLink(destination: HomeView()) {
                    Text("Back to Home")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.blue))
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .background(Color.white)
        .navigationTitle("")
    }
}

#Preview {
    WorkoutView()
}


