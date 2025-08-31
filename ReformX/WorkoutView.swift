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
// Users can see exercise details and return to the home screen
struct WorkoutView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isHeaderAnimated = false
    
    // Sample exercise data - in a real app, this would come from a database
    // We're using the ExerciseItem struct defined in HomeView.swift
    private let exercises: [ExerciseItem] = [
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
                        
                        Text("Chest and Shoulders Focus")
                            .font(.title2)
                            .foregroundColor(.black.opacity(0.7))
                            .offset(y: isHeaderAnimated ? 0 : 30)
                            .opacity(isHeaderAnimated ? 1.0 : 0.0)
                            .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.2), value: isHeaderAnimated)
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    // MARK: - Exercise List with Staggered Animations
                    // Each exercise animates in with a slight delay for a wave effect
                    VStack(spacing: 12) {
                        ForEach(Array(exercises.enumerated()), id: \.offset) { index, item in
                            ExerciseRow(item: item, index: index)
                                .padding(.horizontal)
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
            }
        }
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        ))
    }
}

// MARK: - Preview
// Shows the view in Xcode's canvas for design review
#Preview {
    WorkoutView()
}


