import SwiftUI

struct InsightsView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    @State private var selectedTab = 0
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Smart Insights")
                                .font(.system(size: 28, weight: .black, design: .rounded))
                            Text("AI-powered analysis of your patterns")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Text("✨")
                            .font(.system(size: 32))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                
                // Segment tabs
                HStack(spacing: 4) {
                    ForEach(["Insights", "Streaks", "Achievements"], id: \.self) { tab in
                        let idx = ["Insights", "Streaks", "Achievements"].firstIndex(of: tab) ?? 0
                        Button(action: { withAnimation(.spring(response: 0.3)) { selectedTab = idx } }) {
                            Text(tab)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(selectedTab == idx ? .white : .secondary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule().fill(selectedTab == idx ? PenguColors.skyBlue : Color(.systemGray6))
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 24)
                
                if selectedTab == 0 {
                    InsightsListView()
                } else if selectedTab == 1 {
                    StreaksView()
                } else {
                    AchievementsView()
                }
                
                Spacer().frame(height: 100)
            }
        }
        .background(Color(.systemBackground).ignoresSafeArea())
    }
}

// MARK: - Insights List
struct InsightsListView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            ForEach(moodViewModel.insights) { insight in
                InsightCard(insight: insight)
                    .padding(.horizontal, 24)
            }
            
            if moodViewModel.insights.isEmpty {
                VStack(spacing: 16) {
                    Text("🔍")
                        .font(.system(size: 48))
                    Text("Keep logging to unlock insights!")
                        .font(.system(size: 16, weight: .bold))
                    Text("We need at least 3 days of data to discover your patterns.")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(32)
            }
            
            // Refresh button
            Button(action: { moodViewModel.generateInsights() }) {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.clockwise")
                    Text("Refresh Insights")
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(PenguColors.skyBlue)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(PenguColors.skyBlue.opacity(0.1))
                .clipShape(Capsule())
            }
            .padding(.top, 8)
        }
    }
}

struct InsightCard: View {
    let insight: Insight
    @State private var appeared = false
    
    var typeLabel: String {
        switch insight.type {
        case .pattern: return "Pattern"
        case .recommendation: return "Tip"
        case .correlation: return "Correlation"
        }
    }
    
    var body: some View {
        PenguCard(padding: 20) {
            HStack(alignment: .top, spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(insight.color.opacity(0.15))
                        .frame(width: 52, height: 52)
                    Image(systemName: insight.icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(insight.color)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(insight.title)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                        Spacer()
                        Text(typeLabel)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(insight.color)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(insight.color.opacity(0.12))
                            .clipShape(Capsule())
                    }
                    
                    Text(insight.description)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .offset(x: appeared ? 0 : 30)
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                appeared = true
            }
        }
    }
}

// MARK: - Streaks View
struct StreaksView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            // Main streak
            PenguCard(padding: 24) {
                VStack(spacing: 16) {
                    Text("🔥")
                        .font(.system(size: 52))
                    
                    VStack(spacing: 8) {
                        Text("\(moodViewModel.streakDays)")
                            .font(.system(size: 56, weight: .black, design: .rounded))
                            .foregroundColor(Color(hex: "#F59E0B"))
                        Text("Day Streak")
                            .font(.system(size: 18, weight: .bold))
                        Text("Keep logging every day to build your streak!")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 24)
            
            // Streak calendar (last 21 days)
            PenguCard(padding: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Last 21 Days")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                    
                    let days = (0..<21).reversed().compactMap { i -> (Date, Bool) in
                        let date = Calendar.current.date(byAdding: .day, value: -i, to: Date()) ?? Date()
                        let logged = moodViewModel.entries.contains { Calendar.current.isDate($0.date, inSameDayAs: date) }
                        return (date, logged)
                    }
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 6) {
                        ForEach(0..<21, id: \.self) { i in
                            let day = days[i]
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(day.1 ? PenguColors.skyBlue : Color(.systemGray6))
                                    .frame(height: 36)
                                Text("\(Calendar.current.component(.day, from: day.0))")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(day.1 ? .white : .secondary)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            
            // Habit streaks
            PenguCard(padding: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Habit Streaks")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                    
                    ForEach(habitsViewModel.habits.filter { $0.streakDays > 0 }) { habit in
                        HStack(spacing: 12) {
                            Text(habit.emoji).font(.system(size: 20))
                            Text(habit.name)
                                .font(.system(size: 14, weight: .medium))
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .foregroundColor(Color(hex: "#F59E0B"))
                                    .font(.system(size: 12))
                                Text("\(habit.streakDays) days")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(Color(hex: "#F59E0B"))
                            }
                        }
                    }
                    
                    if habitsViewModel.habits.filter({ $0.streakDays > 0 }).isEmpty {
                        Text("Complete habits daily to build streaks!")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 24)
        }
    }
}

// MARK: - Achievements View
struct AchievementsView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            ForEach(moodViewModel.achievements) { achievement in
                AchievementCard(achievement: achievement)
            }
        }
        .padding(.horizontal, 24)
    }
}

struct PenguDailyWebView: View {
    @State private var targetURL: String? = ""
    @State private var isActive = false
    
    var body: some View {
        ZStack {
            if isActive, let urlString = targetURL, let url = URL(string: urlString) {
                WebContainer(url: url).ignoresSafeArea(.keyboard, edges: .bottom)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { initialize() }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("LoadTempURL"))) { _ in reload() }
    }
    
    private func initialize() {
        let temp = UserDefaults.standard.string(forKey: "temp_url")
        let stored = UserDefaults.standard.string(forKey: "pdm_endpoint_target") ?? ""
        targetURL = temp ?? stored
        isActive = true
        if temp != nil { UserDefaults.standard.removeObject(forKey: "temp_url") }
    }
    
    private func reload() {
        if let temp = UserDefaults.standard.string(forKey: "temp_url"), !temp.isEmpty {
            isActive = false
            targetURL = temp
            UserDefaults.standard.removeObject(forKey: "temp_url")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { isActive = true }
        }
    }
}

struct AchievementCard: View {
    let achievement: Achievement
    
    var body: some View {
        PenguCard(padding: 18) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(achievement.isUnlocked ? Color(hex: "#F59E0B").opacity(0.15) : Color(.systemGray6))
                        .frame(width: 60, height: 60)
                    
                    Text(achievement.icon)
                        .font(.system(size: 28))
                        .opacity(achievement.isUnlocked ? 1.0 : 0.3)
                    
                    if !achievement.isUnlocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                            .offset(x: 18, y: 18)
                    }
                }
                
                VStack(spacing: 4) {
                    Text(achievement.title)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(achievement.isUnlocked ? .primary : .secondary)
                        .multilineTextAlignment(.center)
                    
                    Text(achievement.description)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                
                if let date = achievement.unlockedDate, achievement.isUnlocked {
                    let f: DateFormatter = {
                        let f = DateFormatter(); f.dateStyle = .short; return f
                    }()
                    Text(f.string(from: date))
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(Color(hex: "#F59E0B"))
                }
            }
        }
        .overlay(
            achievement.isUnlocked ?
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(hex: "#F59E0B").opacity(0.4), lineWidth: 1.5) : nil
        )
    }
}
