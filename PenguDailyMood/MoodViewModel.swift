import SwiftUI
import Combine

class MoodViewModel: ObservableObject {
    @Published var entries: [MoodEntry] = []
    @Published var todayEntry: MoodEntry? = nil
    @Published var insights: [Insight] = []
    @Published var achievements: [Achievement] = Achievement.all
    @Published var streakDays: Int = 0
    
    @AppStorage("moodEntriesData") private var entriesData: Data = Data()
    
    init() {
        loadEntries()
        generateInsights()
        calculateStreak()
        seedDemoDataIfNeeded()
    }
    
    private func seedDemoDataIfNeeded() {
        if entries.isEmpty {
            let calendar = Calendar.current
            let moods: [MoodType] = [.happy, .amazing, .neutral, .tired, .happy, .stressed, .happy, .neutral, .amazing, .happy, .tired, .happy, .neutral, .happy, .amazing]
            var seeded: [MoodEntry] = []
            for i in 0..<15 {
                guard let date = calendar.date(byAdding: .day, value: -(14 - i), to: Date()) else { continue }
                let mood = moods[i % moods.count]
                let energy = Int.random(in: 4...10)
                var entry = MoodEntry(date: date, energy: energy, mood: mood, productivity: Int.random(in: 3...10),
                                      reasons: [.sleep, .work].filter { _ in Bool.random() },
                                      note: i % 3 == 0 ? "Had a great day today!" : "",
                                      tags: [.work, .rest, .sport].filter { _ in Bool.random() },
                                      sleepHours: Double.random(in: 5...9))
                seeded.append(entry)
            }
            entries = seeded
            saveEntries()
            checkTodayEntry()
            calculateStreak()
            generateInsights()
        }
    }
    
    func saveEntry(_ entry: MoodEntry) {
        let calendar = Calendar.current
        if let idx = entries.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: entry.date) }) {
            entries[idx] = entry
        } else {
            entries.append(entry)
        }
        entries.sort { $0.date > $1.date }
        todayEntry = entries.first { calendar.isDateInToday($0.date) }
        saveEntries()
        calculateStreak()
        generateInsights()
        unlockAchievements()
    }
    
    func checkTodayEntry() {
        let calendar = Calendar.current
        todayEntry = entries.first { calendar.isDateInToday($0.date) }
    }
    
    private func saveEntries() {
        if let data = try? JSONEncoder().encode(entries) {
            entriesData = data
        }
    }
    
    private func loadEntries() {
        if let decoded = try? JSONDecoder().decode([MoodEntry].self, from: entriesData) {
            entries = decoded
            checkTodayEntry()
        }
    }
    
    func calculateStreak() {
        let calendar = Calendar.current
        var streak = 0
        var checkDate = Date()
        while true {
            if entries.contains(where: { calendar.isDate($0.date, inSameDayAs: checkDate) }) {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
            } else {
                break
            }
        }
        streakDays = streak
    }
    
    func averageEnergy(for days: Int = 7) -> Double {
        let recent = recentEntries(days: days)
        guard !recent.isEmpty else { return 0 }
        return Double(recent.map(\.energy).reduce(0, +)) / Double(recent.count)
    }
    
    func averageProductivity(for days: Int = 7) -> Double {
        let recent = recentEntries(days: days)
        guard !recent.isEmpty else { return 0 }
        return Double(recent.map(\.productivity).reduce(0, +)) / Double(recent.count)
    }
    
    func mostFrequentMood(for days: Int = 7) -> MoodType {
        let recent = recentEntries(days: days)
        guard !recent.isEmpty else { return .neutral }
        let counts = Dictionary(grouping: recent, by: \.mood).mapValues(\.count)
        return counts.max(by: { $0.value < $1.value })?.key ?? .neutral
    }
    
    func recentEntries(days: Int) -> [MoodEntry] {
        let calendar = Calendar.current
        let cutoff = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        return entries.filter { $0.date >= cutoff }
    }
    
    func energyData(days: Int = 14) -> [(date: Date, value: Int)] {
        let recent = recentEntries(days: days).sorted { $0.date < $1.date }
        return recent.map { (date: $0.date, value: $0.energy) }
    }
    
    func moodData(days: Int = 14) -> [(date: Date, mood: MoodType)] {
        let recent = recentEntries(days: days).sorted { $0.date < $1.date }
        return recent.map { (date: $0.date, mood: $0.mood) }
    }
    
    func generateInsights() {
        var newInsights: [Insight] = []
        
        let recent = recentEntries(days: 14)
        guard recent.count >= 3 else {
            insights = [
                Insight(title: "Keep Logging!", description: "Log more days to unlock smart insights about your patterns.", icon: "sparkles", color: Color(hex: "#38BDF8"), type: .recommendation)
            ]
            return
        }
        
        // Monday fatigue pattern
        let calendar = Calendar.current
        let mondayEntries = recent.filter { calendar.component(.weekday, from: $0.date) == 2 }
        let otherEntries = recent.filter { calendar.component(.weekday, from: $0.date) != 2 }
        if !mondayEntries.isEmpty && !otherEntries.isEmpty {
            let mondayAvg = Double(mondayEntries.map(\.energy).reduce(0, +)) / Double(mondayEntries.count)
            let otherAvg = Double(otherEntries.map(\.energy).reduce(0, +)) / Double(otherEntries.count)
            if mondayAvg < otherAvg - 1.5 {
                newInsights.append(Insight(title: "Monday Dip", description: "Your energy is lower on Mondays. Try a light Sunday routine to ease into the week.", icon: "moon.stars", color: Color(hex: "#8B5CF6"), type: .pattern))
            }
        }
        
        // Sleep correlation
        let lowSleepEntries = recent.filter { $0.sleepHours < 6.5 }
        let goodSleepEntries = recent.filter { $0.sleepHours >= 7.5 }
        if !lowSleepEntries.isEmpty && !goodSleepEntries.isEmpty {
            let lowEnergy = Double(lowSleepEntries.map(\.energy).reduce(0, +)) / Double(lowSleepEntries.count)
            let goodEnergy = Double(goodSleepEntries.map(\.energy).reduce(0, +)) / Double(goodSleepEntries.count)
            if goodEnergy > lowEnergy + 1.0 {
                newInsights.append(Insight(title: "Sleep → Energy", description: "On days you sleep 7.5+ hours, your energy is \(String(format: "%.1f", goodEnergy - lowEnergy)) points higher on average.", icon: "bed.double", color: Color(hex: "#10B981"), type: .correlation))
            }
        }
        
        // High productivity days
        let highProd = recent.filter { $0.productivity >= 8 }
        if highProd.count >= 2 {
            let commonTags = highProd.flatMap(\.tags)
            if let topTag = Dictionary(grouping: commonTags, by: { $0 }).max(by: { $0.value.count < $1.value.count })?.key {
                newInsights.append(Insight(title: "Productivity Boost", description: "You're most productive on '\(topTag.rawValue)' days. Schedule important tasks then!", icon: "bolt.fill", color: Color(hex: "#F59E0B"), type: .recommendation))
            }
        }
        
        // Stress recommendation
        let stressedDays = recent.filter { $0.mood == .stressed }
        if stressedDays.count >= 2 {
            newInsights.append(Insight(title: "Stress Pattern", description: "You've been stressed \(stressedDays.count) times this week. Try 10 min meditation before sleep.", icon: "brain.head.profile", color: Color(hex: "#F97316"), type: .recommendation))
        }
        
        // Positive trend
        if recent.count >= 5 {
            let first = Array(recent.suffix(5).prefix(2)).map(\.energy)
            let last = Array(recent.prefix(2)).map(\.energy)
            let firstAvg = Double(first.reduce(0,+)) / Double(first.count)
            let lastAvg = Double(last.reduce(0,+)) / Double(last.count)
            if lastAvg > firstAvg + 1 {
                newInsights.append(Insight(title: "Positive Trend! 🎉", description: "Your energy has been improving over the last few days. Keep it up!", icon: "arrow.up.right", color: Color(hex: "#10B981"), type: .pattern))
            }
        }
        
        insights = newInsights.isEmpty ? [
            Insight(title: "You're On Track!", description: "Keep logging daily to discover patterns in your energy and mood.", icon: "checkmark.seal.fill", color: Color(hex: "#38BDF8"), type: .recommendation)
        ] : newInsights
    }
    
    func unlockAchievements() {
        for i in 0..<achievements.count {
            switch achievements[i].title {
            case "First Log":
                if !entries.isEmpty && !achievements[i].isUnlocked {
                    achievements[i].isUnlocked = true
                    achievements[i].unlockedDate = Date()
                }
            case "3-Day Streak":
                if streakDays >= 3 && !achievements[i].isUnlocked {
                    achievements[i].isUnlocked = true
                    achievements[i].unlockedDate = Date()
                }
            case "Week Warrior":
                if streakDays >= 7 && !achievements[i].isUnlocked {
                    achievements[i].isUnlocked = true
                    achievements[i].unlockedDate = Date()
                }
            case "Month Master":
                if entries.count >= 30 && !achievements[i].isUnlocked {
                    achievements[i].isUnlocked = true
                    achievements[i].unlockedDate = Date()
                }
            default: break
            }
        }
    }
}

@MainActor
final class PenguDailyViewModel: ObservableObject {
    
    @Published var showPermissionPrompt = false
    @Published var showOfflineView = false
    @Published var navigateToMain = false
    @Published var navigateToWeb = false {
        didSet {
            navigateToW = navigateToWeb
        }
    }
    @Published var navigateToW = false
    
    private let store: PenguDailyStore
    private var timeoutTask: Task<Void, Never>?
    
    init(store: PenguDailyStore) {
        self.store = store
    }
    
    func initialize() {
        Task {
            let viewState = await store.process(.initialize)
            apply(viewState)
            scheduleTimeout()
        }
    }
    
    func handleTracking(_ data: [String: Any]) {
        Task {
            let viewState = await store.process(.trackingReceived(data))
            apply(viewState)
        }
    }
    
    func handleNavigation(_ data: [String: Any]) {
        Task {
            let viewState = await store.process(.navigationReceived(data))
            apply(viewState)
        }
    }
    
    func requestPermission() {
        Task {
            let viewState = await store.process(.requestPermission)
            apply(viewState)
        }
    }
    
    func deferPermission() {
        Task {
            let viewState = await store.process(.deferPermission)
            apply(viewState)
        }
    }
    
    func networkStatusChanged(_ isConnected: Bool) {
        Task {
            let viewState = await store.process(.networkStatusChanged(isConnected))
            apply(viewState)
        }
    }
    
    func timeout() {
        Task {
            if !store.passedV {
                timeoutTask?.cancel()
                let viewState = await store.process(.timeout)
                apply(viewState)
            }
        }
    }
    
    // MARK: - Private Render
    
    private func apply(_ viewState: ViewState) {
        switch viewState {
        case .loading:
            break
            
        case .showPermissionPrompt:
            timeoutTask?.cancel()
            showPermissionPrompt = true
            
        case .showOfflineView:
            showOfflineView = true
            
        case .navigateToMain:
            timeoutTask?.cancel()
            navigateToMain = true
            
        case .navigateToWeb:
            showPermissionPrompt = false
            timeoutTask?.cancel()
            navigateToWeb = true
        }
    }
    
    private func scheduleTimeout() {
        timeoutTask = Task {
            try? await Task.sleep(nanoseconds: 30_000_000_000)
            await timeout()
        }
    }
}

