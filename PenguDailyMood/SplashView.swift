import SwiftUI
import Combine
import Network

struct SplashView: View {
    @State private var penguinScale: CGFloat = 0
    @State private var penguinOpacity: Double = 0
    @State private var titleOffset: CGFloat = 30
    @State private var titleOpacity: Double = 0
    @State private var loadDoadIndex: Int = 0
    @State private var networkMonitor = NWPathMonitor()
    @State private var cancellables = Set<AnyCancellable>()
    @State private var subtitleOpacity: Double = 0
    @State private var snowflakes: [SnowflakeData] = []
    @State private var ringScale: CGFloat = 0.5
    @State private var ringOpacity: Double = 0
    @StateObject private var viewModel: PenguDailyViewModel
    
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
                // Background
                LinearGradient(
                    colors: [Color(hex: "#0C1A2E"), Color(hex: "#0F2744"), Color(hex: "#164E72")],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()
                
                GeometryReader { geometry in
                    Image(geometry.size.width > geometry.size.height ? "loading_splash_bg2" : "loading_splash_bg")
                        .resizable().scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .ignoresSafeArea().opacity(0.7)
                        .blur(radius: 8)
                }
                .ignoresSafeArea()
                
                // Animated rings
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .stroke(Color(hex: "#38BDF8").opacity(0.1 - Double(i) * 0.02), lineWidth: 1)
                        .frame(width: CGFloat(200 + i * 80), height: CGFloat(200 + i * 80))
                        .scaleEffect(ringScale + CGFloat(i) * 0.1)
                        .opacity(ringOpacity)
                }
                
                NavigationLink(
                    destination: PenguDailyWebView().navigationBarHidden(true),
                    isActive: $viewModel.navigateToW
                ) { EmptyView() }
                
                NavigationLink(
                    destination: RootView().navigationBarBackButtonHidden(true),
                    isActive: $viewModel.navigateToMain
                ) { EmptyView() }
                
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
                        ForEach(0..<2, id: \.self) { i in
                            Circle()
                                .fill(i == loadDoadIndex ? Color(hex: "#38BDF8") : Color.white.opacity(0.3))
                                .frame(width: i == loadDoadIndex ? 10 : 6, height: i == loadDoadIndex ? 10 : 6)
                        }
                    }
                    .opacity(subtitleOpacity)
                    .padding(.bottom, 50)
                }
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
        
        withAnimation(.linear(duration: 0.4).repeatForever(autoreverses: true)) {
            loadDoadIndex = 1
        }
    }
}

