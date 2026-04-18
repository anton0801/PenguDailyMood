import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentPage = 0
    @State private var dragOffset: CGFloat = 0
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            penguinMood: "neutral",
            title: "Track Your Energy\nEvery Day",
            subtitle: "Log how you feel, how much energy you have, and what shaped your day.",
            accent: Color(hex: "#38BDF8"),
            backgroundColors: [Color(hex: "#0C1A2E"), Color(hex: "#0F2744"), Color(hex: "#164E72")]
        ),
        OnboardingPage(
            penguinMood: "tired",
            title: "Understand Your Mood\n& Productivity",
            subtitle: "Discover patterns in your energy and see what boosts or drains you.",
            accent: Color(hex: "#8B5CF6"),
            backgroundColors: [Color(hex: "#1A0B2E"), Color(hex: "#2D1B6B"), Color(hex: "#1A0B2E")]
        ),
        OnboardingPage(
            penguinMood: "amazing",
            title: "Build Better\nDaily Habits",
            subtitle: "Track habits, earn streaks, and let Pengu celebrate your wins with you! 🎉",
            accent: Color(hex: "#10B981"),
            backgroundColors: [Color(hex: "#042F2E"), Color(hex: "#064E3B"), Color(hex: "#0C1A2E")]
        )
    ]
    
    var body: some View {
        ZStack {
            // Animated background
            LinearGradient(
                colors: pages[currentPage].backgroundColors,
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.6), value: currentPage)
            
            SnowOverlay()
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button(action: completeOnboarding) {
                        Text("Skip")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 60)
                
                Spacer()
                
                // Pages
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { idx in
                        OnboardingPageView(page: pages[idx])
                            .tag(idx)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.spring(response: 0.5, dampingFraction: 0.8), value: currentPage)
                
                Spacer()
                
                // Dots + buttons
                VStack(spacing: 24) {
                    // Page dots
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { idx in
                            Capsule()
                                .fill(idx == currentPage ? pages[currentPage].accent : Color.white.opacity(0.3))
                                .frame(width: idx == currentPage ? 24 : 8, height: 8)
                                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: currentPage)
                        }
                    }
                    
                    // Button
                    Button(action: nextOrFinish) {
                        HStack(spacing: 12) {
                            Text(currentPage == pages.count - 1 ? "Start" : "Next")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                            Image(systemName: currentPage == pages.count - 1 ? "star.fill" : "arrow.right")
                                .font(.system(size: 16, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 48)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(pages[currentPage].accent)
                                .shadow(color: pages[currentPage].accent.opacity(0.5), radius: 12, y: 4)
                        )
                    }
                    .scaleEffect(1.0)
                }
                .padding(.bottom, 60)
            }
        }
    }
    
    func nextOrFinish() {
        if currentPage < pages.count - 1 {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                currentPage += 1
            }
        } else {
            completeOnboarding()
        }
    }
    
    func completeOnboarding() {
        appState.hasCompletedOnboarding = true
    }
}

struct OnboardingPage {
    let penguinMood: String
    let title: String
    let subtitle: String
    let accent: Color
    let backgroundColors: [Color]
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var appeared = false
    
    var body: some View {
        VStack(spacing: 32) {
            // Penguin with glow
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [page.accent.opacity(0.3), .clear],
                            center: .center, startRadius: 0, endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                    .scaleEffect(appeared ? 1.0 : 0.5)
                
                PenguinView(mood: page.penguinMood, size: 140)
                    .scaleEffect(appeared ? 1.0 : 0.3)
                    .opacity(appeared ? 1 : 0)
            }
            
            // Text
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .offset(y: appeared ? 0 : 20)
                    .opacity(appeared ? 1 : 0)
                
                Text(page.subtitle)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .offset(y: appeared ? 0 : 20)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.15), value: appeared)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
                appeared = true
            }
        }
        .onDisappear { appeared = false }
    }
}
