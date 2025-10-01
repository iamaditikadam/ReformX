import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @Environment(\.dismiss) private var dismiss
    @State private var showLogoutAlert = false
    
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
            
            Spacer()
            
            // Profile options (placeholder for future features)
            VStack(spacing: 16) {
                ProfileOptionRow(icon: "person.circle", title: "Edit Profile", action: {})
                ProfileOptionRow(icon: "bell", title: "Notifications", action: {})
                ProfileOptionRow(icon: "gear", title: "Settings", action: {})
                ProfileOptionRow(icon: "questionmark.circle", title: "Help & Support", action: {})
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

#Preview {
    ProfileView()
}


