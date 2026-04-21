import SwiftUI
import Foundation

// MARK: - User Model
struct User: Codable, Identifiable {
    var id: String
    var name: String
    var email: String
    var avatarColor: String
    var penguinMood: String
    var joinDate: Date
    var streakDays: Int
    var totalLogs: Int
    
    static let demo = User(
        id: "demo_user",
        name: "Alex Penguin",
        email: "demo@pengu.app",
        avatarColor: "#38BDF8",
        penguinMood: "happy",
        joinDate: Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date(),
        streakDays: 7,
        totalLogs: 23
    )
}

enum AppIntent {
    case initialize
    case trackingReceived([String: Any])
    case navigationReceived([String: Any])
    case validateData
    case executeBusinessLogic
    case requestPermission
    case deferPermission
    case timeout
    case networkStatusChanged(Bool)
}

struct MoodEntry: Codable, Identifiable {
    var id: String = UUID().uuidString
    var date: Date
    var energy: Int          // 1–10
    var mood: MoodType
    var productivity: Int    // 1–10
    var reasons: [MoodReason]
    var note: String
    var tags: [DayTag]
    var sleepHours: Double
    
    static func empty() -> MoodEntry {
        MoodEntry(date: Date(), energy: 5, mood: .neutral, productivity: 5, reasons: [], note: "", tags: [], sleepHours: 7)
    }
}

enum MoodType: String, Codable, CaseIterable {
    case amazing = "amazing"
    case happy = "happy"
    case neutral = "neutral"
    case tired = "tired"
    case stressed = "stressed"
    case sad = "sad"
    
    var emoji: String {
        switch self {
        case .amazing: return "🤩"
        case .happy: return "😊"
        case .neutral: return "😐"
        case .tired: return "😴"
        case .stressed: return "😤"
        case .sad: return "😢"
        }
    }
    
    var label: String { rawValue.capitalized }
    
    var penguinMood: String {
        switch self {
        case .amazing, .happy: return "happy"
        case .neutral: return "neutral"
        case .tired: return "tired"
        case .stressed, .sad: return "sad"
        }
    }
    
    var color: Color {
        switch self {
        case .amazing: return Color(hex: "#F59E0B")
        case .happy: return Color(hex: "#10B981")
        case .neutral: return Color(hex: "#38BDF8")
        case .tired: return Color(hex: "#8B5CF6")
        case .stressed: return Color(hex: "#F97316")
        case .sad: return Color(hex: "#6B7280")
        }
    }
}

enum MoodReason: String, Codable, CaseIterable {
    case sleep = "Sleep"
    case work = "Work"
    case stress = "Stress"
    case food = "Food"
    case exercise = "Exercise"
    case social = "Social"
    case weather = "Weather"
    case health = "Health"
    
    var emoji: String {
        switch self {
        case .sleep: return "💤"
        case .work: return "💼"
        case .stress: return "⚡"
        case .food: return "🥗"
        case .exercise: return "🏃"
        case .social: return "👥"
        case .weather: return "☁️"
        case .health: return "❤️"
        }
    }
}

enum DayTag: String, Codable, CaseIterable {
    case work = "Work"
    case rest = "Rest"
    case sport = "Sport"
    case social = "Social"
    case creative = "Creative"
    case travel = "Travel"
    case family = "Family"
    case learning = "Learning"
    
    var color: Color {
        switch self {
        case .work: return Color(hex: "#3B82F6")
        case .rest: return Color(hex: "#8B5CF6")
        case .sport: return Color(hex: "#10B981")
        case .social: return Color(hex: "#F59E0B")
        case .creative: return Color(hex: "#EC4899")
        case .travel: return Color(hex: "#F97316")
        case .family: return Color(hex: "#EF4444")
        case .learning: return Color(hex: "#06B6D4")
        }
    }
}

enum ViewState {
    case loading
    case showPermissionPrompt
    case showOfflineView
    case navigateToMain
    case navigateToWeb
}

enum MVIError: Error {
    case validationFailed
    case networkError
    case timeout
    case notFound
}

struct StoredState {
    var tracking: [String: String]
    var navigation: [String: String]
    var endpoint: String?
    var mode: String?
    var isFirstLaunch: Bool
    var permission: PermissionData
    
    struct PermissionData {
        var isGranted: Bool
        var isDenied: Bool
        var lastAsked: Date?
    }
}

// MARK: - Habit Model
struct Habit: Codable, Identifiable {
    var id: String = UUID().uuidString
    var name: String
    var emoji: String
    var color: String
    var frequency: HabitFrequency
    var completedDates: [Date]
    var createdDate: Date
    var streakDays: Int
    
    var isCompletedToday: Bool {
        let calendar = Calendar.current
        return completedDates.contains { calendar.isDateInToday($0) }
    }
    
    var weekProgress: Double {
        let calendar = Calendar.current
        let weekDays = (0..<7).compactMap { calendar.date(byAdding: .day, value: -$0, to: Date()) }
        let completed = weekDays.filter { day in
            completedDates.contains { calendar.isDate($0, inSameDayAs: day) }
        }.count
        return Double(completed) / 7.0
    }
    
    static var defaults: [Habit] {
        [
            Habit(name: "Drink Water", emoji: "💧", color: "#38BDF8", frequency: .daily, completedDates: [Date()], createdDate: Date(), streakDays: 3),
            Habit(name: "Exercise", emoji: "🏃", color: "#10B981", frequency: .daily, completedDates: [], createdDate: Date(), streakDays: 0),
            Habit(name: "Read", emoji: "📚", color: "#8B5CF6", frequency: .daily, completedDates: [Date()], createdDate: Date(), streakDays: 5),
            Habit(name: "Meditate", emoji: "🧘", color: "#F59E0B", frequency: .daily, completedDates: [], createdDate: Date(), streakDays: 0)
        ]
    }
}
enum NetworkError: Error {
    case invalidURL
    case requestFailed
    case decodingFailed
    case noDataAvailable
}

enum HabitFrequency: String, Codable, CaseIterable {
    case daily = "Daily"
    case weekdays = "Weekdays"
    case weekly = "Weekly"
}

// MARK: - Insight Model
struct Insight: Identifiable {
    var id: String = UUID().uuidString
    var title: String
    var description: String
    var icon: String
    var color: Color
    var type: InsightType
}

enum InsightType {
    case pattern, recommendation, correlation
}

struct ValidationRow: Codable {
    let id: Int?
    let isValid: Bool
    let createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case isValid = "is_valid"
        case createdAt = "created_at"
    }
}

// MARK: - Achievement Model
struct Achievement: Identifiable, Codable {
    var id: String = UUID().uuidString
    var title: String
    var description: String
    var icon: String
    var unlockedDate: Date?
    var isUnlocked: Bool
    
    static var all: [Achievement] {
        [
            Achievement(title: "First Log", description: "Log your first day", icon: "⭐", unlockedDate: Date(), isUnlocked: true),
            Achievement(title: "3-Day Streak", description: "Log 3 days in a row", icon: "🔥", unlockedDate: nil, isUnlocked: false),
            Achievement(title: "Week Warrior", description: "Log 7 days in a row", icon: "🏆", unlockedDate: nil, isUnlocked: false),
            Achievement(title: "Habit Builder", description: "Complete 5 habits", icon: "💪", unlockedDate: nil, isUnlocked: false),
            Achievement(title: "Energy Master", description: "Reach energy 10 three times", icon: "⚡", unlockedDate: nil, isUnlocked: false),
            Achievement(title: "Month Master", description: "Log 30 days total", icon: "📅", unlockedDate: nil, isUnlocked: false)
        ]
    }
}

struct MainApplicationState {
    var tracking: [String: String]
    var navigation: [String: String]
    var endpoint: String?
    var mode: String?
    var isFirstLaunch: Bool
    var permission: PermissionState
    var metadata: [String: String]
    var isLocked: Bool
    
    struct PermissionState {
        var isGranted: Bool
        var isDenied: Bool
        var lastAsked: Date?
        
        var canAsk: Bool {
            guard !isGranted && !isDenied else { return false }
            if let date = lastAsked {
                return Date().timeIntervalSince(date) / 86400 >= 3
            }
            return true
        }
        
        static var initial: PermissionState {
            PermissionState(isGranted: false, isDenied: false, lastAsked: nil)
        }
    }
    
    func isOrganic() -> Bool {
        tracking["af_status"] == "Organic"
    }
    
    func hasTracking() -> Bool {
        !tracking.isEmpty
    }
    
    static var initial: MainApplicationState {
        MainApplicationState(
            tracking: [:],
            navigation: [:],
            endpoint: nil,
            mode: nil,
            isFirstLaunch: true,
            permission: .initial,
            metadata: [:],
            isLocked: false
        )
    }
}
