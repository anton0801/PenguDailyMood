import SwiftUI
import Combine

class AppState: ObservableObject {
    @AppStorage("appTheme") var appTheme: String = "system" {
        didSet { updateColorScheme() }
    }
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @AppStorage("accentColorName") var accentColorName: String = "blue"
    
    @Published var colorScheme: ColorScheme? = nil
    @Published var showSplash: Bool = true
    
    init() {
        updateColorScheme()
    }
    
    func updateColorScheme() {
        switch appTheme {
        case "light": colorScheme = .light
        case "dark": colorScheme = .dark
        default: colorScheme = nil
        }
    }
    
    var accentColor: Color {
        switch accentColorName {
        case "purple": return Color(hex: "#8B5CF6")
        case "mint": return Color(hex: "#10B981")
        case "coral": return Color(hex: "#F97316")
        case "pink": return Color(hex: "#EC4899")
        default: return Color(hex: "#38BDF8")
        }
    }
}
