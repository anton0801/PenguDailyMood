import SwiftUI
import WebKit

struct MainTabView: View {
    @State private var selectedTab = 0
    @EnvironmentObject var moodViewModel: MoodViewModel
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                HomeView()
                    .tag(0)
                AnalyticsView()
                    .tag(1)
                HabitsView()
                    .tag(2)
                InsightsView()
                    .tag(3)
                ProfileView()
                    .tag(4)
            }
            .tabViewStyle(DefaultTabViewStyle())
            
            // Custom Tab Bar
            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }
}

struct WebContainer: UIViewRepresentable {
    let url: URL
    func makeCoordinator() -> WebCoordinator { WebCoordinator() }
    func makeUIView(context: Context) -> WKWebView {
        let webView = buildWebView(coordinator: context.coordinator)
        context.coordinator.webView = webView
        context.coordinator.loadURL(url, in: webView)
        Task { await context.coordinator.loadCookies(in: webView) }
        return webView
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    
    private func buildWebView(coordinator: WebCoordinator) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.processPool = WKProcessPool()
        let preferences = WKPreferences()
        preferences.javaScriptEnabled = true
        preferences.javaScriptCanOpenWindowsAutomatically = true
        configuration.preferences = preferences
        let contentController = WKUserContentController()
        let script = WKUserScript(
            source: """
            (function() {
                const meta = document.createElement('meta');
                meta.name = 'viewport';
                meta.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no';
                document.head.appendChild(meta);
                const style = document.createElement('style');
                style.textContent = `body{touch-action:pan-x pan-y;-webkit-user-select:none;}input,textarea{font-size:16px!important;}`;
                document.head.appendChild(style);
                document.addEventListener('gesturestart', e => e.preventDefault());
                document.addEventListener('gesturechange', e => e.preventDefault());
            })();
            """,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: false
        )
        contentController.addUserScript(script)
        configuration.userContentController = contentController
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        let pagePreferences = WKWebpagePreferences()
        pagePreferences.allowsContentJavaScript = true
        configuration.defaultWebpagePreferences = pagePreferences
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.scrollView.minimumZoomScale = 1.0
        webView.scrollView.maximumZoomScale = 1.0
        webView.scrollView.bounces = false
        webView.scrollView.bouncesZoom = false
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.navigationDelegate = coordinator
        webView.uiDelegate = coordinator
        return webView
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    @Environment(\.colorScheme) var colorScheme
    
    let tabs: [(icon: String, label: String)] = [
        ("house.fill", "Home"),
        ("chart.line.uptrend.xyaxis", "Stats"),
        ("checkmark.circle.fill", "Habits"),
        ("sparkles", "Insights"),
        ("person.fill", "Profile")
    ]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { idx in
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = idx
                    }
                }) {
                    VStack(spacing: 4) {
                        if selectedTab == idx {
                            Circle()
                                .fill(PenguColors.skyBlue.opacity(0.15))
                                .frame(width: 48, height: 36)
                                .overlay(
                                    Image(systemName: tabs[idx].icon)
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(PenguColors.skyBlue)
                                )
                        } else {
                            Image(systemName: tabs[idx].icon)
                                .font(.system(size: 20, weight: .regular))
                                .foregroundColor(colorScheme == .dark ? Color.white.opacity(0.4) : Color(hex: "#94A3B8"))
                                .frame(width: 48, height: 36)
                        }
                        
                        Text(tabs[idx].label)
                            .font(.system(size: 10, weight: selectedTab == idx ? .bold : .regular))
                            .foregroundColor(selectedTab == idx ? PenguColors.skyBlue : (colorScheme == .dark ? Color.white.opacity(0.4) : Color(hex: "#94A3B8")))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, 24)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(colorScheme == .dark ? Color(hex: "#0C1A2E") : Color.white)
                .shadow(color: .black.opacity(colorScheme == .dark ? 0.4 : 0.12), radius: 20, y: -4)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}
