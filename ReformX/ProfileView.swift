import SwiftUI

struct ProfileView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("Profile")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.black)
            Text("Coming soon…")
                .foregroundColor(.black.opacity(0.7))
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
    }
}

#Preview {
    ProfileView()
}


