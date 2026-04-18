import SwiftUI

@main
struct PenguDailyMoodApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var moodViewModel = MoodViewModel()
    @StateObject private var habitsViewModel = HabitsViewModel()
    @StateObject private var notificationsManager = NotificationsManager()
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(authViewModel)
                .environmentObject(moodViewModel)
                .environmentObject(habitsViewModel)
                .environmentObject(notificationsManager)
                .preferredColorScheme(appState.colorScheme)
        }
    }
}
