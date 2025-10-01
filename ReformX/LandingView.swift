//
//  LandingView.swift
//  ReformX
//
//  Interactive onboarding flow with 3 feature screens and smooth animations.
//  Users can swipe between screens or use page indicators to navigate.
//

import SwiftUI

struct LandingView: View {
    @State private var currentPage = 0
    @State private var dragOffset: CGFloat = 0
    
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573)
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dynamic background gradient that changes based on current page
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white,
                        accentPink.opacity(0.05 + Double(currentPage) * 0.05)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.5), value: currentPage)
                
                VStack(spacing: 0) {
                    // Page content
                    TabView(selection: $currentPage) {
                        // Screen 0: Welcome Screen
                        WelcomeScreen(accentColor: accentPink)
                            .tag(0)
                        
                        // Screen 1: Nutrition Tracking
                        OnboardingScreen(
                            icon: "chart.pie.fill",
                            title: "Track Your Nutrition",
                            subtitle: "Monitor your daily calorie intake and macro nutrients with our intuitive tracking system.",
                            image: "nutrition_illustration",
                            accentColor: accentPink
                        )
                        .tag(1)
                        
                        // Screen 2: Workout Plans
                        OnboardingScreen(
                            icon: "figure.strengthtraining.traditional",
                            title: "Personalized Workouts",
                            subtitle: "Get custom exercise routines tailored to your fitness goals and experience level.",
                            image: "workout_illustration",
                            accentColor: accentPink
                        )
                        .tag(2)
                        
                        // Screen 3: Goal Achievement
                        OnboardingScreen(
                            icon: "target",
                            title: "Achieve Your Goals",
                            subtitle: "Set meaningful targets and track your progress with detailed analytics and insights.",
                            image: "goals_illustration",
                            accentColor: accentPink
                        )
                        .tag(3)
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    .animation(.easeInOut(duration: 0.3), value: currentPage)
                    
                    // Bottom section with page indicators and action button
                    VStack(spacing: 30) {
                        // Page indicators
                        HStack(spacing: 8) {
                            ForEach(0..<4, id: \.self) { index in
                                Circle()
                                    .fill(currentPage == index ? accentPink : accentPink.opacity(0.3))
                                    .frame(width: currentPage == index ? 12 : 8, height: currentPage == index ? 12 : 8)
                                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentPage)
                            }
                        }
                        .padding(.top, 20)
                        
                        // Get Started button (only on final screen)
                        if currentPage == 3 {
                            NavigationLink(destination: LoginView()) {
                                HStack {
                                    Text("Get Started")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.white)
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 60)
                                .background(
                                    RoundedRectangle(cornerRadius: 30)
                                        .fill(accentPink)
                                        .shadow(color: accentPink.opacity(0.4), radius: 16, x: 0, y: 8)
                                )
                            }
                            .buttonStyle(ScaleButtonStyle())
                            .padding(.horizontal, 40)
                        }
                        
                        // Skip button (on first three screens)
                        if currentPage < 3 {
                            NavigationLink(destination: LoginView()) {
                                Text("Skip")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.black.opacity(0.6))
                            }
                            .padding(.bottom, 20)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Individual Onboarding Screen Component
struct OnboardingScreen: View {
    let icon: String
    let title: String
    let subtitle: String
    let image: String
    let accentColor: Color
    
    @State private var animateIcon = false
    @State private var animateText = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Icon with animation
            ZStack {
                Circle()
                    .fill(accentColor.opacity(0.1))
                    .frame(width: 140, height: 140)
                    .scaleEffect(animateIcon ? 1.0 : 0.8)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2), value: animateIcon)
                
                Image(systemName: icon)
                    .font(.system(size: 60, weight: .medium))
                    .foregroundColor(accentColor)
                    .scaleEffect(animateIcon ? 1.0 : 0.5)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1), value: animateIcon)
            }
            .padding(.top, 60)
            
            // Text content with staggered animation
            VStack(spacing: 20) {
                Text(title)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .opacity(animateText ? 1.0 : 0.0)
                    .offset(y: animateText ? 0 : 20)
                    .animation(.easeOut(duration: 0.6).delay(0.3), value: animateText)
                
                Text(subtitle)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(.black.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 40)
                    .opacity(animateText ? 1.0 : 0.0)
                    .offset(y: animateText ? 0 : 20)
                    .animation(.easeOut(duration: 0.6).delay(0.5), value: animateText)
            }
            
            Spacer()
            
            // Decorative illustration placeholder
            RoundedRectangle(cornerRadius: 20)
                .fill(accentColor.opacity(0.1))
                .frame(height: 200)
                .overlay(
                    VStack(spacing: 12) {
                        Image(systemName: icon)
                            .font(.system(size: 40, weight: .light))
                            .foregroundColor(accentColor.opacity(0.6))
                        Text("Illustration")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(accentColor.opacity(0.6))
                    }
                )
                .padding(.horizontal, 40)
                .opacity(animateText ? 1.0 : 0.0)
                .offset(y: animateText ? 0 : 30)
                .animation(.easeOut(duration: 0.6).delay(0.7), value: animateText)
        }
        .onAppear {
            animateIcon = true
            animateText = true
        }
        .onDisappear {
            animateIcon = false
            animateText = false
        }
    }
}

// MARK: - Welcome Screen Component
struct WelcomeScreen: View {
    let accentColor: Color
    
    @State private var animateLogo = false
    @State private var animateText = false
    @State private var animateSubtext = false
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // App logo with animation
            VStack(spacing: 50) {
                // App logo
                Image("logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 140, height: 140)
                    .scaleEffect(animateLogo ? 1.0 : 0.5)
                    .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.1), value: animateLogo)
                
                // App name
                Text("ReformX")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(accentColor)
                    .shadow(color: accentColor.opacity(0.3), radius: 8, x: 0, y: 4)
                    .opacity(animateText ? 1.0 : 0.0)
                    .offset(y: animateText ? 0 : 30)
                    .animation(.easeOut(duration: 0.8).delay(0.3), value: animateText)
                
                // Modern tagline - one word per line
                VStack(spacing: 12) {
                    Text("Redefine")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.black.opacity(0.9))
                        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                        .opacity(animateSubtext ? 1.0 : 0.0)
                        .offset(x: animateSubtext ? 0 : -20)
                        .animation(.easeOut(duration: 0.6).delay(0.6), value: animateSubtext)
                    
                    Text("Your")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.black.opacity(0.9))
                        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                        .opacity(animateSubtext ? 1.0 : 0.0)
                        .offset(x: animateSubtext ? 0 : 20)
                        .animation(.easeOut(duration: 0.6).delay(0.8), value: animateSubtext)
                    
                    Text("Limits")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.black.opacity(0.9))
                        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                        .opacity(animateSubtext ? 1.0 : 0.0)
                        .offset(x: animateSubtext ? 0 : -20)
                        .animation(.easeOut(duration: 0.6).delay(1.0), value: animateSubtext)
                }
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            animateLogo = true
            animateText = true
            animateSubtext = true
        }
        .onDisappear {
            animateLogo = false
            animateText = false
            animateSubtext = false
        }
    }
}

// MARK: - Custom Button Style for Scale Animation
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Preview
#Preview {
    LandingView()
}
