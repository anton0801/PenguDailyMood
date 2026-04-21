import SwiftUI

struct RootView: View {
    
    @StateObject private var appState = AppState()
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var moodViewModel = MoodViewModel()
    @StateObject private var habitsViewModel = HabitsViewModel()
    @StateObject private var notificationsManager = NotificationsManager()
    
    var body: some View {
        Group {
            if !authViewModel.isLoggedIn {
                LoginView()
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .opacity))
            } else if !appState.hasCompletedOnboarding {
                OnboardingView()
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .opacity))
            } else {
                MainTabView()
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .opacity))
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: authViewModel.isLoggedIn)
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: appState.hasCompletedOnboarding)
        .environmentObject(appState)
        .environmentObject(authViewModel)
        .environmentObject(moodViewModel)
        .environmentObject(habitsViewModel)
        .environmentObject(notificationsManager)
        .preferredColorScheme(appState.colorScheme)
    }
}

final class UserDefaultsStorageService: StorageService {
    private let store = UserDefaults(suiteName: "group.pengudaily.storage")!
    private let cache = UserDefaults.standard
    
    private enum Key {
        static let tracking = "pdm_tracking_payload"
        static let navigation = "pdm_navigation_payload"
        static let endpoint = "pdm_endpoint_target"
        static let mode = "pdm_mode_active"
        static let firstLaunch = "pdm_first_launch_flag"
        static let permGranted = "pdm_perm_granted"
        static let permDenied = "pdm_perm_denied"
        static let permDate = "pdm_perm_date"
    }
    
    func saveTracking(_ data: [String: String]) {
        if let json = toJSON(data) {
            store.set(json, forKey: Key.tracking)
        }
    }
    
    func saveNavigation(_ data: [String: String]) {
        if let json = toJSON(data) {
            let encoded = encode(json)
            store.set(encoded, forKey: Key.navigation)
        }
    }
    
    func saveEndpoint(_ url: String) {
        store.set(url, forKey: Key.endpoint)
        cache.set(url, forKey: Key.endpoint)
    }
    
    func saveMode(_ mode: String) {
        store.set(mode, forKey: Key.mode)
    }
    
    func savePermissions(_ permission: MainApplicationState.PermissionState) {
        store.set(permission.isGranted, forKey: Key.permGranted)
        store.set(permission.isDenied, forKey: Key.permDenied)
        if let date = permission.lastAsked {
            store.set(date.timeIntervalSince1970 * 1000, forKey: Key.permDate)
        }
    }
    
    func markLaunched() {
        store.set(true, forKey: Key.firstLaunch)
    }
    
    func loadState() -> StoredState {
        var tracking: [String: String] = [:]
        if let json = store.string(forKey: Key.tracking),
           let dict = fromJSON(json) {
            tracking = dict
        }
        
        var navigation: [String: String] = [:]
        if let encoded = store.string(forKey: Key.navigation),
           let json = decode(encoded),
           let dict = fromJSON(json) {
            navigation = dict
        }
        
        let endpoint = store.string(forKey: Key.endpoint)
        let mode = store.string(forKey: Key.mode)
        let isFirstLaunch = !store.bool(forKey: Key.firstLaunch)
        
        let granted = store.bool(forKey: Key.permGranted)
        let denied = store.bool(forKey: Key.permDenied)
        let ts = store.double(forKey: Key.permDate)
        let date = ts > 0 ? Date(timeIntervalSince1970: ts / 1000) : nil
        
        return StoredState(
            tracking: tracking,
            navigation: navigation,
            endpoint: endpoint,
            mode: mode,
            isFirstLaunch: isFirstLaunch,
            permission: StoredState.PermissionData(
                isGranted: granted,
                isDenied: denied,
                lastAsked: date
            )
        )
    }
    
    private func toJSON(_ dict: [String: String]) -> String? {
        guard let data = try? JSONSerialization.data(withJSONObject: dict.mapValues { $0 as Any }),
              let string = String(data: data, encoding: .utf8) else { return nil }
        return string
    }
    
    private func fromJSON(_ string: String) -> [String: String]? {
        guard let data = string.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return dict.mapValues { "\($0)" }
    }
    
    private func encode(_ string: String) -> String {
        Data(string.utf8).base64EncodedString()
            .replacingOccurrences(of: "=", with: "$")
            .replacingOccurrences(of: "+", with: "%")
    }
    
    private func decode(_ string: String) -> String? {
        let base64 = string
            .replacingOccurrences(of: "$", with: "=")
            .replacingOccurrences(of: "%", with: "+")
        guard let data = Data(base64Encoded: base64),
              let str = String(data: data, encoding: .utf8) else { return nil }
        return str
    }
}
