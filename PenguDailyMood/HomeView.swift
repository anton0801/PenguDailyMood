import SwiftUI

struct HomeView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    @State private var showDailyCheck = false
    @State private var showDailyLog = false
    @State private var showQuickCheck = false
    @Environment(\.colorScheme) var colorScheme
    
    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good Morning" }
        if hour < 17 { return "Good Afternoon" }
        return "Good Evening"
    }
    
    var penguinMoodString: String {
        moodViewModel.todayEntry?.mood.penguinMood ?? "happy"
    }
    
    var body: some View {
        ZStack {
            backgroundView
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(greeting + ",")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.secondary)
                            Text(authViewModel.currentUser?.name ?? "Friend")
                                .font(.system(size: 24, weight: .black, design: .rounded))
                                .foregroundColor(.primary)
                        }
                        Spacer()
                        // Streak badge
                        VStack(spacing: 2) {
                            Text("🔥")
                                .font(.system(size: 20))
                            Text("\(moodViewModel.streakDays)")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: "#F59E0B"))
                            Text("days")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(colorScheme == .dark ? Color(hex: "#1E3A5F") : Color(hex: "#FFF7ED"))
                        )
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 60)
                    
                    // Penguin hero card
                    PenguCard(padding: 24) {
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [Color(hex: "#38BDF8").opacity(0.2), .clear],
                                            center: .center, startRadius: 0, endRadius: 80
                                        )
                                    )
                                    .frame(width: 160, height: 160)
                                
                                PenguinView(mood: penguinMoodString, size: 120)
                            }
                            
                            // Today's status
                            if let entry = moodViewModel.todayEntry {
                                VStack(spacing: 8) {
                                    Text("Today's Check: Complete ✓")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundColor(PenguColors.success)
                                    
                                    HStack(spacing: 16) {
                                        MoodStatPill(label: "Energy", value: "\(entry.energy)/10", color: PenguColors.skyBlue)
                                        MoodStatPill(label: "Mood", value: entry.mood.emoji, color: entry.mood.color)
                                        MoodStatPill(label: "Productivity", value: "\(entry.productivity)/10", color: PenguColors.success)
                                    }
                                }
                            } else {
                                VStack(spacing: 8) {
                                    Text("How are you feeling today?")
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundColor(.primary)
                                    Text("Pengu is waiting for your check-in!")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Action buttons
                    VStack(spacing: 12) {
                        Button(action: { showDailyCheck = true }) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(moodViewModel.todayEntry != nil ? "Update Today" : "Log Day")
                                        .font(.system(size: 18, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                    Text("Track energy, mood & productivity")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.white.opacity(0.8))
                                }
                                Spacer()
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(.white)
                            }
                            .padding(20)
                            .background(
                                LinearGradient(colors: [Color(hex: "#38BDF8"), Color(hex: "#0EA5E9")],
                                               startPoint: .leading, endPoint: .trailing)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .shadow(color: Color(hex: "#38BDF8").opacity(0.4), radius: 12, y: 4)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        HStack(spacing: 12) {
                            ActionCard(icon: "bolt.fill", title: "Quick\nCheck", color: Color(hex: "#F59E0B")) {
                                showQuickCheck = true
                            }
                            ActionCard(icon: "pencil.line", title: "Daily\nLog", color: Color(hex: "#8B5CF6")) {
                                showDailyLog = true
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Week overview
                    WeekOverviewCard()
                        .padding(.horizontal, 24)
                    
                    // Habits quick view
                    HabitsQuickCard()
                        .padding(.horizontal, 24)
                    
                    Spacer().frame(height: 100)
                }
            }
        }
        .sheet(isPresented: $showDailyCheck) {
            DailyCheckView()
        }
        .sheet(isPresented: $showDailyLog) {
            DailyLogView()
        }
        .sheet(isPresented: $showQuickCheck) {
            QuickCheckView()
        }
    }
    
    @ViewBuilder
    var backgroundView: some View {
        if colorScheme == .dark {
            Color(hex: "#080F1C").ignoresSafeArea()
        } else {
            Color(hex: "#F8FBFF").ignoresSafeArea()
        }
    }
}

struct MoodStatPill: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct ActionCard: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    @State private var pressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(color)
                }
                Text(title)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                Spacer()
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
            )
            .scaleEffect(pressed ? 0.96 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.spring(response: 0.2)) { pressed = true } }
                .onEnded { _ in withAnimation(.spring(response: 0.2)) { pressed = false } }
        )
    }
}

struct WeekOverviewCard: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    
    var weekDays: [(label: String, date: Date)] {
        let calendar = Calendar.current
        return (0..<7).reversed().compactMap { i -> (String, Date)? in
            guard let date = calendar.date(byAdding: .day, value: -i, to: Date()) else { return nil }
            let label = i == 0 ? "Today" : calendar.shortWeekdaySymbols[calendar.component(.weekday, from: date) - 1]
            return (label, date)
        }
    }
    
    var body: some View {
        PenguCard(padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                Text("This Week")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                HStack(spacing: 6) {
                    ForEach(weekDays, id: \.1) { day in
                        WeekDayDot(label: day.label, date: day.1)
                    }
                }
            }
        }
    }
}

struct WeekDayDot: View {
    let label: String
    let date: Date
    @EnvironmentObject var moodViewModel: MoodViewModel
    
    var entry: MoodEntry? {
        let cal = Calendar.current
        return moodViewModel.entries.first { cal.isDate($0.date, inSameDayAs: date) }
    }
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(entry != nil ? entry!.mood.color.opacity(0.2) : Color(.systemGray6))
                    .frame(width: 38, height: 38)
                if let entry = entry {
                    Text(entry.mood.emoji)
                        .font(.system(size: 18))
                } else {
                    Circle()
                        .fill(Color(.systemGray4))
                        .frame(width: 10, height: 10)
                }
            }
            Text(label)
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct HabitsQuickCard: View {
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    
    var body: some View {
        PenguCard(padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Today's Habits")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                    Spacer()
                    Text("\(habitsViewModel.habits.filter(\.isCompletedToday).count)/\(habitsViewModel.habits.count)")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(PenguColors.skyBlue)
                }
                
                EnergyBar(value: habitsViewModel.todayCompletionRate, height: 10)
                
                VStack(spacing: 10) {
                    ForEach(habitsViewModel.habits.prefix(3)) { habit in
                        HabitQuickRow(habit: habit)
                    }
                }
            }
        }
    }
}

struct HabitQuickRow: View {
    let habit: Habit
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    
    var body: some View {
        HStack(spacing: 12) {
            Text(habit.emoji)
                .font(.system(size: 20))
            Text(habit.name)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.primary)
            Spacer()
            Button(action: { habitsViewModel.toggleToday(habit) }) {
                ZStack {
                    Circle()
                        .fill(habit.isCompletedToday ? PenguColors.success : Color(.systemGray5))
                        .frame(width: 28, height: 28)
                    if habit.isCompletedToday {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}

// MARK: - SnowflakeData
struct SnowflakeData: Identifiable {
    let id = UUID()
    var x: CGFloat
    var delay: Double
}
