//
//  HomeView.swift
//  ReformX
//

import SwiftUI

private let accentPinkColor = Color(red: 0.984, green: 0.435, blue: 0.573)

private struct RoundedCorners: Shape {
    var radius: CGFloat = 24
    var corners: UIRectCorner = [.topLeft, .topRight]
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect,
                                byRoundingCorners: corners,
                                cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

private struct NutritionRing: View {
    let progress: Double  // 0.0 ... 1.0
    let caloriesGoal: Int
    let caloriesConsumed: Int
    
    var remaining: Int { max(caloriesGoal - caloriesConsumed, 0) }
    
    private func ringColor(for progress: Double) -> Color {
        let p = min(max(progress, 0), 1)
        // Hue from red (0.0) to green (~0.33) as progress increases
        return Color(hue: 0.33 * p, saturation: 0.9, brightness: 0.95)
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.black, lineWidth: 4)
                .opacity(0.2)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(ringColor(for: progress), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.3), value: progress)
            VStack(spacing: 4) {
                Text("\(remaining)")
                    .font(.system(size: 34, weight: .bold))
                VStack(spacing: 2) {
                    Text("Calories")
                        .font(.system(size: 12, weight: .regular))
                    Text("remaining")
                        .font(.system(size: 12, weight: .regular))
                }
            }
        }
        .frame(width: 180, height: 180)
    }
}

private struct ExerciseItem {
    let title: String
    let systemImage: String
    let detail: String
}

private struct ExerciseRow: View {
    let item: ExerciseItem
    
    var body: some View {
        HStack(spacing: 8) {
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
            
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.black)
                Text(item.detail)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.black.opacity(0.6))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
    }
}

private struct ExerciseListCard: View {
    let exercises: [ExerciseItem]
    
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(exercises.enumerated()), id: \.offset) { index, item in
                ExerciseRow(item: item)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                if index < exercises.count - 1 {
                    Divider()
                        .background(Color.black.opacity(0.08))
                        .padding(.horizontal, 12)
                }
            }
        }
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
        .padding(.horizontal, 20)
    }
}

struct HomeView: View {
    @State private var caloriesGoal: Int = 1300
    @State private var caloriesConsumed: Int = 1000
    @State private var showingLogCalories = false
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573)
    
    private let exercises: [ExerciseItem] = [
        ExerciseItem(title: "Push Ups", systemImage: "figure.strengthtraining.traditional", detail: "3 sets × 12 reps"),
        ExerciseItem(title: "Bench Press", systemImage: "dumbbell", detail: "4 sets × 8–10 reps"),
        ExerciseItem(title: "Incline Press", systemImage: "arrow.up.right.circle", detail: "3 sets × 10–12 reps"),
        ExerciseItem(title: "Shoulder Press", systemImage: "figure.strengthtraining.functional", detail: "4 sets × 8–10 reps")
    ]
    
    private let bottomBarHeight: CGFloat = 110
    private enum ActiveSheet: Identifiable { case log, meals, profile; var id: Int { switch self { case .log: return 0; case .meals: return 1; case .profile: return 2 } } }
    @State private var activeSheet: ActiveSheet?
    
    var progress: Double {
        guard caloriesGoal > 0 else { return 0 }
        return min(Double(caloriesConsumed) / Double(caloriesGoal), 1.0)
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HStack(spacing: 0) {
                        Text("Reform")
                            .font(.system(size: 32, weight: .bold))
                        Image("logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 42, height: 42)
                      
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 24)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Hey Sumit,")
                            .font(.system(size: 22, weight: .bold))
                        Text("Today’s Nutrition")
                            .font(.system(size: 34, weight: .bold))

                        VStack(alignment: .leading, spacing: 16) {
                            HStack(alignment: .center, spacing: 24) {
                                NutritionRing(progress: progress, caloriesGoal: caloriesGoal, caloriesConsumed: caloriesConsumed)
                                VStack(alignment: .leading, spacing: 10) {
                                    Group {
                                        Text("Carbs")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundColor(.blue)
                                        Text("140 g")
                                    }
                                    Group {
                                        Text("Protein")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundColor(.purple)
                                        Text("27 g")
                                    }
                                    Group {
                                        Text("Fats")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundColor(.orange)
                                        Text("45 g")
                                    }
                                }
                                .foregroundColor(.black)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white)
                            )
                            .shadow(color: accentPink.opacity(0.2), radius: 14, x: 0, y: 8)
                        }
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 20)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Workout of the Day")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 20)
                        Text("Chest and Shoulders")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 20)
                        
                        NavigationLink(destination: WorkoutView()) {
                            ExerciseListCard(exercises: exercises)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.bottom, bottomBarHeight + 20) // space for bottom bar
                }
            }
            
            // Bottom fixed nav bar
            VStack(spacing: 0) {
                HStack {
                    Button(action: { activeSheet = .meals }) {
                        Image(systemName: "fork.knife")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.black)
                            .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 2)
                    }
                    Spacer()
                    Button(action: {
                        activeSheet = .log
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color(red: 0.984, green: 0.435, blue: 0.573))
                                .frame(width: 90, height: 90)
                                .shadow(color: Color(red: 0.984, green: 0.435, blue: 0.573).opacity(0.25), radius: 8, x: 0, y: 4)
                            Image(systemName: "plus")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    Spacer()
                    Button(action: { activeSheet = .profile }) {
                        Image(systemName: "person.crop.circle")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.black)
                            .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 2)
                    }
                }
                .padding(.horizontal,45)
                .frame(height: bottomBarHeight)
                .background(
                    RoundedCorners(radius: 24, corners: [.topLeft, .topRight])
                        .fill(Color.white)
                )
                .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: -2)
            }
            .padding(.bottom, -32)
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .ignoresSafeArea(edges: .bottom)
        }
        .background(Color.white)
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .log:
                LogCaloriesView()
            case .meals:
                MealsView()
            case .profile:
                ProfileView()
            }
        }
    }
}

#Preview {
    HomeView()
}


