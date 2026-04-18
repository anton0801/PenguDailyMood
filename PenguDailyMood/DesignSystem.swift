import SwiftUI

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}

// MARK: - Design Tokens
struct PenguColors {
    static let skyBlue = Color(hex: "#38BDF8")
    static let deepBlue = Color(hex: "#0EA5E9")
    static let iceBlue = Color(hex: "#E0F2FE")
    static let darkNavy = Color(hex: "#0C1A2E")
    static let cardDark = Color(hex: "#0F2744")
    static let cardLight = Color(hex: "#F0F9FF")
    static let snowWhite = Color(hex: "#F8FBFF")
    static let textPrimary = Color(hex: "#0C1A2E")
    static let textSecondary = Color(hex: "#64748B")
    static let success = Color(hex: "#10B981")
    static let warning = Color(hex: "#F59E0B")
    static let danger = Color(hex: "#EF4444")
    
    static let gradientSky = LinearGradient(
        colors: [Color(hex: "#38BDF8"), Color(hex: "#0EA5E9")],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let gradientNight = LinearGradient(
        colors: [Color(hex: "#0C1A2E"), Color(hex: "#0F2744")],
        startPoint: .top, endPoint: .bottom
    )
    static let gradientIce = LinearGradient(
        colors: [Color(hex: "#E0F2FE"), Color(hex: "#BAE6FD")],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let gradientEnergy = LinearGradient(
        colors: [Color(hex: "#F59E0B"), Color(hex: "#F97316")],
        startPoint: .leading, endPoint: .trailing
    )
}

// MARK: - Penguin View
struct PenguinView: View {
    let mood: String
    var size: CGFloat = 120
    @State private var wiggle: Bool = false
    @State private var bounce: Bool = false
    
    var body: some View {
        ZStack {
            // Body
            Ellipse()
                .fill(Color(hex: "#1E293B"))
                .frame(width: size * 0.7, height: size * 0.85)
            
            // Belly
            Ellipse()
                .fill(Color.white)
                .frame(width: size * 0.42, height: size * 0.55)
                .offset(y: size * 0.05)
            
            // Eyes
            HStack(spacing: size * 0.12) {
                EyeView(mood: mood, size: size * 0.14)
                EyeView(mood: mood, size: size * 0.14)
            }
            .offset(y: -size * 0.18)
            
            // Beak
            PenguinBeakView(mood: mood, size: size)
            
            // Cheeks (blush for happy moods)
            if mood == "happy" || mood == "amazing" {
                HStack(spacing: size * 0.32) {
                    Circle()
                        .fill(Color(hex: "#FDA4AF").opacity(0.6))
                        .frame(width: size * 0.12, height: size * 0.1)
                    Circle()
                        .fill(Color(hex: "#FDA4AF").opacity(0.6))
                        .frame(width: size * 0.12, height: size * 0.1)
                }
                .offset(y: -size * 0.1)
            }
            
            // Flippers
            HStack(spacing: size * 0.62) {
                FlipperView(size: size, isLeft: true)
                FlipperView(size: size, isLeft: false)
            }
            .offset(y: size * 0.05)
            
            // Feet
            HStack(spacing: size * 0.2) {
                Ellipse()
                    .fill(Color(hex: "#F97316"))
                    .frame(width: size * 0.2, height: size * 0.1)
                    .rotationEffect(.degrees(-15))
                Ellipse()
                    .fill(Color(hex: "#F97316"))
                    .frame(width: size * 0.2, height: size * 0.1)
                    .rotationEffect(.degrees(15))
            }
            .offset(y: size * 0.44)
            
            // Mood accessories
            moodAccessory
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(wiggle ? 8 : -8), anchor: .bottom)
        .offset(y: bounce ? -8 : 0)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                wiggle = true
            }
            if mood == "happy" || mood == "amazing" {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6).repeatForever(autoreverses: true)) {
                    bounce = true
                }
            }
        }
    }
    
    @ViewBuilder
    var moodAccessory: some View {
        switch mood {
        case "amazing":
            Text("⭐")
                .font(.system(size: size * 0.25))
                .offset(x: size * 0.35, y: -size * 0.35)
        case "tired":
            Text("💤")
                .font(.system(size: size * 0.2))
                .offset(x: size * 0.35, y: -size * 0.3)
        case "stressed":
            Text("⚡")
                .font(.system(size: size * 0.2))
                .offset(x: size * 0.35, y: -size * 0.3)
        case "sad":
            Text("💧")
                .font(.system(size: size * 0.18))
                .offset(x: size * 0.15, y: -size * 0.05)
        default:
            EmptyView()
        }
    }
}

struct EyeView: View {
    let mood: String
    let size: CGFloat
    
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: size, height: size)
            
            if mood == "tired" {
                // Half-closed eyes
                Rectangle()
                    .fill(Color(hex: "#1E293B"))
                    .frame(width: size, height: size * 0.5)
                    .offset(y: size * 0.12)
            } else if mood == "sad" {
                // Droopy eyes
                Circle()
                    .fill(Color(hex: "#1E293B"))
                    .frame(width: size * 0.55, height: size * 0.55)
                    .offset(y: size * 0.1)
            } else if mood == "stressed" {
                // Angry slant (drawn with pupil)
                Circle()
                    .fill(Color(hex: "#1E293B"))
                    .frame(width: size * 0.55, height: size * 0.55)
                // Eyebrow
                Rectangle()
                    .fill(Color(hex: "#1E293B"))
                    .frame(width: size * 0.9, height: size * 0.15)
                    .rotationEffect(.degrees(15))
                    .offset(y: -size * 0.55)
            } else {
                // Normal pupil
                Circle()
                    .fill(Color(hex: "#1E293B"))
                    .frame(width: size * 0.55, height: size * 0.55)
                // Shine
                Circle()
                    .fill(Color.white)
                    .frame(width: size * 0.2, height: size * 0.2)
                    .offset(x: size * 0.12, y: -size * 0.12)
            }
        }
    }
}

struct PenguinBeakView: View {
    let mood: String
    let size: CGFloat
    
    var body: some View {
        ZStack {
            if mood == "happy" || mood == "amazing" {
                // Smile beak
                Path { path in
                    path.move(to: CGPoint(x: -size*0.12, y: 0))
                    path.addQuadCurve(to: CGPoint(x: size*0.12, y: 0), control: CGPoint(x: 0, y: size*0.1))
                }
                .stroke(Color(hex: "#F97316"), lineWidth: size * 0.04)
                .frame(width: size * 0.24, height: size * 0.12)
                .offset(y: -size * 0.07)
                
                Triangle()
                    .fill(Color(hex: "#F97316"))
                    .frame(width: size * 0.18, height: size * 0.12)
                    .offset(y: -size * 0.13)
            } else if mood == "sad" {
                // Sad beak
                Path { path in
                    path.move(to: CGPoint(x: -size*0.1, y: size*0.08))
                    path.addQuadCurve(to: CGPoint(x: size*0.1, y: size*0.08), control: CGPoint(x: 0, y: -size*0.02))
                }
                .stroke(Color(hex: "#F97316"), lineWidth: size * 0.04)
                .frame(width: size * 0.24, height: size * 0.12)
                .offset(y: -size * 0.07)
                
                Triangle()
                    .fill(Color(hex: "#F97316"))
                    .frame(width: size * 0.18, height: size * 0.12)
                    .offset(y: -size * 0.13)
            } else {
                // Neutral beak
                Triangle()
                    .fill(Color(hex: "#F97316"))
                    .frame(width: size * 0.18, height: size * 0.12)
                    .offset(y: -size * 0.1)
            }
        }
    }
}

struct FlipperView: View {
    let size: CGFloat
    let isLeft: Bool
    @State private var angle: Double = 0
    
    var body: some View {
        Ellipse()
            .fill(Color(hex: "#1E293B"))
            .frame(width: size * 0.2, height: size * 0.45)
            .rotationEffect(.degrees(isLeft ? -20 : 20))
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.closeSubpath()
        }
    }
}

// MARK: - Reusable Components

struct PenguCard<Content: View>: View {
    @Environment(\.colorScheme) var colorScheme
    let content: Content
    var padding: CGFloat = 20
    
    init(padding: CGFloat = 20, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(colorScheme == .dark ? Color(hex: "#0F2744") : Color.white)
                    .shadow(color: Color(hex: "#38BDF8").opacity(colorScheme == .dark ? 0.15 : 0.08), radius: 12, x: 0, y: 4)
            )
    }
}

struct PenguButton: View {
    let title: String
    let icon: String?
    let style: ButtonStyle
    let action: () -> Void
    
    enum ButtonStyle {
        case primary, secondary, ghost, danger
    }
    
    init(_ title: String, icon: String? = nil, style: ButtonStyle = .primary, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.style = style
        self.action = action
    }
    
    @State private var pressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
            }
            .foregroundColor(foregroundColor)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(backgroundView)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .scaleEffect(pressed ? 0.97 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) { pressed = true } }
                .onEnded { _ in withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) { pressed = false } }
        )
    }
    
    var foregroundColor: Color {
        switch style {
        case .primary: return .white
        case .secondary: return PenguColors.skyBlue
        case .ghost: return PenguColors.skyBlue
        case .danger: return .white
        }
    }
    
    @ViewBuilder
    var backgroundView: some View {
        switch style {
        case .primary:
            LinearGradient(colors: [Color(hex: "#38BDF8"), Color(hex: "#0EA5E9")], startPoint: .leading, endPoint: .trailing)
        case .secondary:
            Color(hex: "#38BDF8").opacity(0.12)
        case .ghost:
            Color.clear
        case .danger:
            Color(hex: "#EF4444")
        }
    }
}

struct EnergyBar: View {
    let value: Double // 0.0 - 1.0
    var height: CGFloat = 8
    
    var barColor: Color {
        if value < 0.3 { return Color(hex: "#EF4444") }
        if value < 0.6 { return Color(hex: "#F59E0B") }
        return Color(hex: "#10B981")
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height/2)
                    .fill(Color(hex: "#E2E8F0").opacity(0.3))
                
                RoundedRectangle(cornerRadius: height/2)
                    .fill(LinearGradient(colors: [barColor.opacity(0.8), barColor], startPoint: .leading, endPoint: .trailing))
                    .frame(width: geo.size.width * min(max(value, 0), 1))
                    .animation(.spring(response: 0.6, dampingFraction: 0.8), value: value)
            }
        }
        .frame(height: height)
    }
}

struct SnowflakeView: View {
    @State private var opacity: Double = Double.random(in: 0.3...0.8)
    @State private var offset: CGFloat = 0
    
    var body: some View {
        Text("❄️")
            .font(.system(size: CGFloat.random(in: 8...18)))
            .opacity(opacity)
            .offset(y: offset)
            .onAppear {
                withAnimation(.linear(duration: Double.random(in: 3...7)).repeatForever(autoreverses: false)) {
                    offset = 400
                }
            }
    }
}

struct SnowOverlay: View {
    var body: some View {
        ZStack {
            ForEach(0..<12, id: \.self) { i in
                SnowflakeView()
                    .position(
                        x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                        y: CGFloat.random(in: -100...200)
                    )
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

// MARK: - Metric Card
struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        PenguCard(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.system(size: 18, weight: .semibold))
                    Spacer()
                }
                Text(value)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
    }
}
