import SwiftUI
import Combine
import Network

struct SplashView: View {
    // MARK: - Logic state (unchanged)
    @State private var networkMonitor = NWPathMonitor()
    @State private var cancellables = Set<AnyCancellable>()
    @StateObject private var viewModel: PenguDailyViewModel
    
    // MARK: - Visual animation state
    @State private var penguinScale: CGFloat = 0
    @State private var penguinOpacity: Double = 0
    @State private var penguinFloat: CGFloat = 0
    
    @State private var titleOffset: CGFloat = 40
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    
    @State private var ringScale: CGFloat = 0.3
    @State private var ringOpacity: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    
    @State private var orbitAngle: Double = 0
    @State private var glowIntensity: Double = 0.4
    
    @State private var shineOffset: CGFloat = -1.2
    @State private var progressValue: CGFloat = 0
    @State private var progressOpacity: Double = 0
    
    @State private var auroraShift: CGFloat = 0
    @State private var orbOffset1: CGSize = .zero
    @State private var orbOffset2: CGSize = .zero
    @State private var orbOffset3: CGSize = .zero
    
    init() {
        let storage = UserDefaultsStorageService()
        let validation = SupabaseValidationService()
        let network = HTTPNetworkService()
        let notification = SystemNotificationService()
        
        let store = PenguDailyStore(
            storage: storage,
            validation: validation,
            network: network,
            notification: notification
        )
        
        _viewModel = StateObject(wrappedValue: PenguDailyViewModel(store: store))
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                backgroundLayer
                auroraOrbsLayer
                backgroundImageLayer
                particlesLayer
                
                // MARK: - Navigation logic (unchanged)
                NavigationLink(
                    destination: PenguDailyWebView().navigationBarHidden(true),
                    isActive: $viewModel.navigateToW
                ) { EmptyView() }
                
                NavigationLink(
                    destination: RootView().navigationBarBackButtonHidden(true),
                    isActive: $viewModel.navigateToMain
                ) { EmptyView() }
                
                SnowOverlay()
                
                VStack(spacing: 0) {
                    Spacer()
                    penguinBlock
                    Spacer().frame(height: 40)
                    titleBlock
                    Spacer()
                    progressBlock
                        .padding(.bottom, 60)
                }
                .padding(.horizontal, 24)
            }
            .fullScreenCover(isPresented: $viewModel.showPermissionPrompt) {
                PenguDailyNotificationView(viewModel: viewModel)
            }
            .fullScreenCover(isPresented: $viewModel.showOfflineView) {
                UnavailableView()
            }
            .onAppear {
                NotificationCenter.default.publisher(for: Notification.Name("ConversionDataReceived"))
                    .compactMap { $0.userInfo?["conversionData"] as? [String: Any] }
                    .sink { data in
                        viewModel.handleTracking(data)
                    }
                    .store(in: &cancellables)
                setupStreams()
                setupNetworkMonitoring()
                startAnimations()
                viewModel.initialize()
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    // MARK: - Background
    private var backgroundLayer: some View {
        LinearGradient(
            colors: [
                Color(hex: "#05101F"),
                Color(hex: "#0C1A2E"),
                Color(hex: "#0F2744"),
                Color(hex: "#164E72")
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
    
    // Floating aurora-like gradient orbs
    private var auroraOrbsLayer: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(hex: "#38BDF8").opacity(0.35), .clear],
                        center: .center, startRadius: 0, endRadius: 180
                    )
                )
                .frame(width: 360, height: 360)
                .offset(orbOffset1)
                .blur(radius: 30)
            
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(hex: "#7C3AED").opacity(0.28), .clear],
                        center: .center, startRadius: 0, endRadius: 160
                    )
                )
                .frame(width: 320, height: 320)
                .offset(orbOffset2)
                .blur(radius: 40)
            
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(hex: "#22D3EE").opacity(0.22), .clear],
                        center: .center, startRadius: 0, endRadius: 140
                    )
                )
                .frame(width: 280, height: 280)
                .offset(orbOffset3)
                .blur(radius: 35)
        }
        .ignoresSafeArea()
    }
    
    private var backgroundImageLayer: some View {
        GeometryReader { geometry in
            Image(geometry.size.width > geometry.size.height ? "loading_splash_bg2" : "loading_splash_bg")
                .resizable()
                .scaledToFill()
                .frame(width: geometry.size.width, height: geometry.size.height)
                .ignoresSafeArea()
                .opacity(0.35)
                .blur(radius: 12)
                .blendMode(.plusLighter)
        }
        .ignoresSafeArea()
    }
    
    // Animated concentric rings
    private var particlesLayer: some View {
        ZStack {
            ForEach(0..<4, id: \.self) { i in
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color(hex: "#38BDF8").opacity(0.25 - Double(i) * 0.05),
                                Color(hex: "#7C3AED").opacity(0.15 - Double(i) * 0.03)
                            ],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                    .frame(
                        width: CGFloat(220 + i * 70),
                        height: CGFloat(220 + i * 70)
                    )
                    .scaleEffect(ringScale + CGFloat(i) * 0.08)
                    .opacity(ringOpacity)
            }
        }
    }
    
    // MARK: - Penguin block
    private var penguinBlock: some View {
        ZStack {
            // Outer pulsing glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(hex: "#38BDF8").opacity(glowIntensity),
                            Color(hex: "#7C3AED").opacity(glowIntensity * 0.5),
                            .clear
                        ],
                        center: .center, startRadius: 0, endRadius: 130
                    )
                )
                .frame(width: 280, height: 280)
                .scaleEffect(pulseScale)
                .blur(radius: 12)
            
            // Glass ring around penguin
            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.4),
                            Color(hex: "#38BDF8").opacity(0.2),
                            Color.white.opacity(0.05)
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.08),
                                    Color.white.opacity(0.02)
                                ],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                )
                .frame(width: 200, height: 200)
                .shadow(color: Color(hex: "#38BDF8").opacity(0.3), radius: 20, x: 0, y: 8)
            
            // Orbiting particles
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white,
                                Color(hex: "#38BDF8")
                            ],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .frame(width: 6, height: 6)
                    .shadow(color: Color(hex: "#38BDF8"), radius: 6)
                    .offset(x: 100)
                    .rotationEffect(.degrees(orbitAngle + Double(i) * 120))
                    .opacity(penguinOpacity)
            }
            
            // Penguin
            PenguinView(mood: "happy", size: 140)
                .scaleEffect(penguinScale)
                .opacity(penguinOpacity)
                .offset(y: penguinFloat)
                .shadow(color: .black.opacity(0.3), radius: 15, x: 0, y: 10)
        }
    }
    
    // MARK: - Title block
    private var titleBlock: some View {
        VStack(spacing: 10) {
            ZStack {
                // Base title
                Text("Pengu Daily")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color.white,
                                Color(hex: "#BAE6FD")
                            ],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                
                // Shine overlay
                Text("Pengu Daily")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            stops: [
                                .init(color: .clear, location: 0),
                                .init(color: .clear, location: max(0, shineOffset - 0.15)),
                                .init(color: .white.opacity(0.9), location: shineOffset),
                                .init(color: .clear, location: min(1, shineOffset + 0.15)),
                                .init(color: .clear, location: 1)
                            ],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .mask(
                        Text("Pengu Daily")
                            .font(.system(size: 42, weight: .black, design: .rounded))
                    )
            }
            .offset(y: titleOffset)
            .opacity(titleOpacity)
            
            // MOOD badge
            HStack(spacing: 10) {
                Circle()
                    .fill(Color(hex: "#38BDF8"))
                    .frame(width: 5, height: 5)
                    .shadow(color: Color(hex: "#38BDF8"), radius: 4)
                
                Text("MOOD")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .tracking(8)
                    .foregroundColor(Color(hex: "#38BDF8"))
                
                Circle()
                    .fill(Color(hex: "#38BDF8"))
                    .frame(width: 5, height: 5)
                    .shadow(color: Color(hex: "#38BDF8"), radius: 4)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        Capsule()
                            .strokeBorder(Color(hex: "#38BDF8").opacity(0.3), lineWidth: 1)
                    )
            )
            .offset(y: titleOffset)
            .opacity(titleOpacity)
            
            Spacer().frame(height: 8)
            
            Text("Track. Understand. Grow.")
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(Color.white.opacity(0.65))
                .opacity(subtitleOpacity)
        }
    }
    
    // MARK: - Progress block
    private var progressBlock: some View {
        VStack(spacing: 14) {
            // Modern progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Track
                    Capsule()
                        .fill(Color.white.opacity(0.08))
                        .frame(height: 4)
                    
                    // Fill
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#38BDF8"),
                                    Color(hex: "#7C3AED")
                                ],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * progressValue, height: 4)
                        .shadow(color: Color(hex: "#38BDF8").opacity(0.6), radius: 6)
                }
            }
            .frame(height: 4)
            .frame(maxWidth: 180)
            
            Text("Loading...")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .tracking(3)
                .foregroundColor(Color.white.opacity(0.5))
        }
        .opacity(progressOpacity)
    }
    
    // MARK: - Logic methods (unchanged)
    private func setupStreams() {
        NotificationCenter.default.publisher(for: Notification.Name("deeplink_values"))
            .compactMap { $0.userInfo?["deeplinksData"] as? [String: Any] }
            .sink { data in
                viewModel.handleNavigation(data)
            }
            .store(in: &cancellables)
    }
    
    private func setupNetworkMonitoring() {
        networkMonitor.pathUpdateHandler = { path in
            Task { @MainActor in
                viewModel.networkStatusChanged(path.status == .satisfied)
            }
        }
        networkMonitor.start(queue: .global(qos: .background))
    }
    
    // MARK: - Animations
    func startAnimations() {
        // Floating orbs - continuous slow drift
        withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) {
            orbOffset1 = CGSize(width: -80, height: -120)
        }
        withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
            orbOffset2 = CGSize(width: 100, height: 80)
        }
        withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true)) {
            orbOffset3 = CGSize(width: -60, height: 140)
        }
        
        // Rings appear
        withAnimation(.easeOut(duration: 1.0)) {
            ringScale = 1.0
            ringOpacity = 1.0
        }
        
        // Rings gentle pulse
        withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true).delay(1.0)) {
            pulseScale = 1.15
        }
        
        // Glow intensity pulse
        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
            glowIntensity = 0.7
        }
        
        // Penguin entrance
        withAnimation(.spring(response: 0.7, dampingFraction: 0.55).delay(0.3)) {
            penguinScale = 1.0
            penguinOpacity = 1.0
        }
        
        // Penguin floating
        withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true).delay(1.0)) {
            penguinFloat = -8
        }
        
        // Orbital particles rotating
        withAnimation(.linear(duration: 8).repeatForever(autoreverses: false).delay(0.5)) {
            orbitAngle = 360
        }
        
        // Title
        withAnimation(.spring(response: 0.6, dampingFraction: 0.75).delay(0.7)) {
            titleOffset = 0
            titleOpacity = 1.0
        }
        
        // Shine sweep
        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: false).delay(1.5)) {
            shineOffset = 1.5
        }
        
        // Subtitle
        withAnimation(.easeOut(duration: 0.6).delay(1.1)) {
            subtitleOpacity = 1.0
        }
        
        // Progress
        withAnimation(.easeOut(duration: 0.5).delay(1.3)) {
            progressOpacity = 1.0
        }
        
        withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: false).delay(1.3)) {
            progressValue = 1.0
        }
    }
}
