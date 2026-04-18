import SwiftUI

struct SplashView: View {
    @State private var penguinScale: CGFloat = 0
    @State private var penguinOpacity: Double = 0
    @State private var titleOffset: CGFloat = 30
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var snowflakes: [SnowflakeData] = []
    @State private var ringScale: CGFloat = 0.5
    @State private var ringOpacity: Double = 0
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color(hex: "#0C1A2E"), Color(hex: "#0F2744"), Color(hex: "#164E72")],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Animated rings
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .stroke(Color(hex: "#38BDF8").opacity(0.1 - Double(i) * 0.02), lineWidth: 1)
                    .frame(width: CGFloat(200 + i * 80), height: CGFloat(200 + i * 80))
                    .scaleEffect(ringScale + CGFloat(i) * 0.1)
                    .opacity(ringOpacity)
            }
            
            // Snow overlay
            SnowOverlay()
            
            VStack(spacing: 0) {
                Spacer()
                
                // Glow behind penguin
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: "#38BDF8").opacity(0.25), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 90
                        )
                    )
                    .frame(width: 180, height: 180)
                    .overlay(
                        PenguinView(mood: "happy", size: 130)
                            .scaleEffect(penguinScale)
                            .opacity(penguinOpacity)
                    )
                
                Spacer().frame(height: 32)
                
                // App title
                VStack(spacing: 8) {
                    Text("Pengu Daily")
                        .font(.system(size: 38, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .offset(y: titleOffset)
                        .opacity(titleOpacity)
                    
                    Text("MOOD")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .tracking(6)
                        .foregroundColor(Color(hex: "#38BDF8"))
                        .offset(y: titleOffset)
                        .opacity(titleOpacity)
                    
                    Spacer().frame(height: 12)
                    
                    Text("Track. Understand. Grow.")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                        .opacity(subtitleOpacity)
                }
                
                Spacer()
                
                // Ice dots
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .fill(i == 1 ? Color(hex: "#38BDF8") : Color.white.opacity(0.3))
                            .frame(width: i == 1 ? 10 : 6, height: i == 1 ? 10 : 6)
                    }
                }
                .opacity(subtitleOpacity)
                .padding(.bottom, 50)
            }
        }
        .onAppear { startAnimations() }
    }
    
    func startAnimations() {
        // Rings
        withAnimation(.easeOut(duration: 0.8)) {
            ringScale = 1.0
            ringOpacity = 1.0
        }
        
        // Penguin
        withAnimation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.3)) {
            penguinScale = 1.0
            penguinOpacity = 1.0
        }
        
        // Title
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.7)) {
            titleOffset = 0
            titleOpacity = 1.0
        }
        
        // Subtitle
        withAnimation(.easeOut(duration: 0.5).delay(1.1)) {
            subtitleOpacity = 1.0
        }
    }
}
