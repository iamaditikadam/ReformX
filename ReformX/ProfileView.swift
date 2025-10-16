import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @Environment(\.dismiss) private var dismiss
    @State private var showLogoutAlert = false
    @State private var showWeightSheet = false
    @State private var showGoalSheet = false
    @State private var isSaving = false
    
    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 16) {
                Text("Profile")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.black)
                
                // User info
                if let user = authManager.currentUser {
                    VStack(spacing: 8) {
                        // Profile image placeholder
                        Circle()
                            .fill(Color(red: 0.984, green: 0.435, blue: 0.573))
                            .frame(width: 80, height: 80)
                            .overlay(
                                Text(String(user.fullName.prefix(1)))
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)
                            )
                        
                        Text(user.fullName)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.black)
                        
                        Text(user.email)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.black.opacity(0.6))
                    }
                }
            }
            .padding(.top, 40)
            
            // Profile options - centered
            VStack(spacing: 16) {
                ProfileOptionRow(icon: "person.circle", title: "Edit Profile", action: { showWeightSheet = true })
            }
            .padding(.horizontal, 20)
            
            Spacer()
            
            // Logout button
            Button(action: { showLogoutAlert = true }) {
                HStack {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 18, weight: .medium))
                    Text("Sign Out")
                        .font(.system(size: 18, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 55)
                .background(
                    RoundedRectangle(cornerRadius: 27.5)
                        .fill(Color.red)
                )
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .alert("Sign Out", isPresented: $showLogoutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Sign Out", role: .destructive) {
                authManager.logout()
                dismiss()
            }
        } message: {
            Text("Are you sure you want to sign out?")
        }
        // Edit Profile Sheet
        .sheet(isPresented: $showWeightSheet) {
            EditProfileSheet(
                currentWeight: authManager.currentUser?.weightKg,
                currentGoal: authManager.currentUser?.goal,
                onSave: { newWeight, newGoal in
                    isSaving = true
                    var updates: [String: Any] = [:]
                    if let weight = newWeight { updates["weightKg"] = weight }
                    if let goal = newGoal { updates["goal"] = goal }
                    authManager.saveUserData(stage2Data: updates) { _, _ in
                        isSaving = false
                        showWeightSheet = false
                    }
                },
                onCancel: { showWeightSheet = false }
            )
        }
    }
}

// MARK: - Profile Option Row Component
struct ProfileOptionRow: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(Color(red: 0.984, green: 0.435, blue: 0.573))
                    .frame(width: 24)
                
                Text(title)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.black.opacity(0.4))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Edit Profile Sheet
private struct EditProfileSheet: View {
    @State private var weightText: String
    @State private var selectedGoal: String
    let onSave: (Double?, String?) -> Void
    let onCancel: () -> Void
    
    private let goals = [
        "lose_weight",
        "build_muscle", 
        "improve_fitness",
        "maintain_weight",
        "gain_weight"
    ]
    
    init(currentWeight: Double?, currentGoal: String?, onSave: @escaping (Double?, String?) -> Void, onCancel: @escaping () -> Void) {
        self._weightText = State(initialValue: currentWeight != nil ? String(format: "%.1f", currentWeight!) : "")
        self._selectedGoal = State(initialValue: currentGoal ?? "maintain_weight")
        self.onSave = onSave
        self.onCancel = onCancel
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Weight (kg)")) {
                    TextField("e.g. 72.5", text: $weightText)
                        .keyboardType(.decimalPad)
                }
                Section(header: Text("Goal")) {
                    Picker("Goal", selection: $selectedGoal) {
                        ForEach(goals, id: \.self) { goal in
                            Text(displayName(for: goal)).tag(goal)
                        }
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let weight = Double(weightText)
                        onSave(weight, selectedGoal)
                    }
                    .disabled(weightText.isEmpty || Double(weightText) == nil)
                }
            }
        }
    }
    
    private func displayName(for goal: String) -> String {
        switch goal {
        case "lose_weight": return "Lose Weight"
        case "build_muscle": return "Build Muscle"
        case "improve_fitness": return "Improve Fitness"
        case "maintain_weight": return "Maintain Weight"
        case "gain_weight": return "Gain Weight"
        default: return goal
        }
    }
}

#Preview {
    ProfileView()
}


