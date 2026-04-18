import SwiftUI

struct AnalyticsView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    @State private var selectedRange = 7
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Analytics")
                            .font(.system(size: 28, weight: .black, design: .rounded))
                        Text("Your patterns & trends")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    
                    // Range picker
                    HStack(spacing: 2) {
                        ForEach([7, 14, 30], id: \.self) { range in
                            Button(action: { withAnimation { selectedRange = range } }) {
                                Text("\(range)d")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(selectedRange == range ? .white : .secondary)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule().fill(selectedRange == range ? PenguColors.skyBlue : Color(.systemGray6))
                                    )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                
                // Summary cards
                HStack(spacing: 12) {
                    MetricCard(
                        title: "Avg Energy",
                        value: String(format: "%.1f", moodViewModel.averageEnergy(for: selectedRange)),
                        icon: "bolt.fill",
                        color: PenguColors.skyBlue
                    )
                    MetricCard(
                        title: "Avg Productivity",
                        value: String(format: "%.1f", moodViewModel.averageProductivity(for: selectedRange)),
                        icon: "chart.bar.fill",
                        color: PenguColors.success
                    )
                }
                .padding(.horizontal, 24)
                
                HStack(spacing: 12) {
                    MetricCard(
                        title: "Top Mood",
                        value: moodViewModel.mostFrequentMood(for: selectedRange).emoji,
                        icon: "face.smiling",
                        color: moodViewModel.mostFrequentMood(for: selectedRange).color
                    )
                    MetricCard(
                        title: "Days Logged",
                        value: "\(moodViewModel.recentEntries(days: selectedRange).count)",
                        icon: "calendar",
                        color: Color(hex: "#8B5CF6")
                    )
                }
                .padding(.horizontal, 24)
                
                // Energy chart
                PenguCard(padding: 20) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("⚡ Energy Trend")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                        
                        EnergyLineChart(data: moodViewModel.energyData(days: selectedRange))
                            .frame(height: 140)
                    }
                }
                .padding(.horizontal, 24)
                
                // Mood history
                PenguCard(padding: 20) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("😊 Mood History")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                        
                        MoodHistoryChart(data: moodViewModel.moodData(days: selectedRange))
                            .frame(height: 80)
                    }
                }
                .padding(.horizontal, 24)
                
                // Life balance
                PenguCard(padding: 20) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("🌟 Life Balance")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                        
                        LifeBalanceView(entries: moodViewModel.recentEntries(days: selectedRange))
                    }
                }
                .padding(.horizontal, 24)
                
                // Recent entries
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recent Entries")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .padding(.horizontal, 24)
                    
                    ForEach(moodViewModel.entries.prefix(5)) { entry in
                        EntryRowCard(entry: entry)
                            .padding(.horizontal, 24)
                    }
                }
                
                Spacer().frame(height: 100)
            }
        }
        .background(Color(.systemBackground).ignoresSafeArea())
    }
}

// MARK: - Energy Line Chart
struct EnergyLineChart: View {
    let data: [(date: Date, value: Int)]
    
    var body: some View {
        GeometryReader { geo in
            if data.isEmpty {
                Text("No data yet — start logging!")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ZStack {
                    // Grid lines
                    ForEach([2, 5, 8], id: \.self) { level in
                        let y = geo.size.height - (CGFloat(level) / 10.0) * geo.size.height
                        Path { path in
                            path.move(to: CGPoint(x: 0, y: y))
                            path.addLine(to: CGPoint(x: geo.size.width, y: y))
                        }
                        .stroke(Color(.systemGray5), lineWidth: 1)
                    }
                    
                    // Area fill
                    areaPath(geo: geo)
                        .fill(
                            LinearGradient(
                                colors: [PenguColors.skyBlue.opacity(0.3), .clear],
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                    
                    // Line
                    linePath(geo: geo)
                        .stroke(PenguColors.skyBlue, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                    
                    // Dots
                    ForEach(0..<data.count, id: \.self) { i in
                        let point = pointAt(i: i, geo: geo)
                        Circle()
                            .fill(PenguColors.skyBlue)
                            .frame(width: 8, height: 8)
                            .position(point)
                    }
                    
                    // Date labels
                    ForEach(stride(from: 0, to: data.count, by: max(1, data.count / 5)).map { $0 }, id: \.self) { i in
                        let point = pointAt(i: i, geo: geo)
                        Text(shortDate(data[i].date))
                            .font(.system(size: 9))
                            .foregroundColor(.secondary)
                            .position(x: point.x, y: geo.size.height + 12)
                    }
                }
            }
        }
    }
    
    func pointAt(i: Int, geo: GeometryProxy) -> CGPoint {
        guard data.count > 1 else { return CGPoint(x: geo.size.width/2, y: geo.size.height/2) }
        let x = CGFloat(i) / CGFloat(data.count - 1) * geo.size.width
        let y = geo.size.height - (CGFloat(data[i].value) / 10.0) * geo.size.height
        return CGPoint(x: x, y: y)
    }
    
    func linePath(geo: GeometryProxy) -> Path {
        Path { path in
            guard data.count > 0 else { return }
            path.move(to: pointAt(i: 0, geo: geo))
            for i in 1..<data.count {
                path.addLine(to: pointAt(i: i, geo: geo))
            }
        }
    }
    
    func areaPath(geo: GeometryProxy) -> Path {
        Path { path in
            guard data.count > 0 else { return }
            path.move(to: CGPoint(x: 0, y: geo.size.height))
            path.addLine(to: pointAt(i: 0, geo: geo))
            for i in 1..<data.count {
                path.addLine(to: pointAt(i: i, geo: geo))
            }
            path.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height))
            path.closeSubpath()
        }
    }
    
    func shortDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "d/M"
        return f.string(from: date)
    }
}

// MARK: - Mood History Chart
struct MoodHistoryChart: View {
    let data: [(date: Date, mood: MoodType)]
    
    var body: some View {
        GeometryReader { geo in
            if data.isEmpty {
                Text("No data yet")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                HStack(spacing: 4) {
                    ForEach(0..<data.count, id: \.self) { i in
                        VStack(spacing: 4) {
                            Text(data[i].mood.emoji)
                                .font(.system(size: 18))
                            Text(shortDate(data[i].date))
                                .font(.system(size: 8))
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }
    
    func shortDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "d"
        return f.string(from: date)
    }
}

// MARK: - Life Balance
struct LifeBalanceView: View {
    let entries: [MoodEntry]
    
    var metrics: [(label: String, value: Double, color: Color)] {
        guard !entries.isEmpty else { return [] }
        let avgEnergy = Double(entries.map(\.energy).reduce(0,+)) / Double(entries.count) / 10.0
        let avgProd = Double(entries.map(\.productivity).reduce(0,+)) / Double(entries.count) / 10.0
        let avgSleep = min(entries.map(\.sleepHours).reduce(0,+) / Double(entries.count) / 9.0, 1.0)
        let moodScore = entries.map { mood -> Double in
            switch mood.mood {
            case .amazing: return 1.0
            case .happy: return 0.8
            case .neutral: return 0.6
            case .tired: return 0.4
            case .stressed: return 0.3
            case .sad: return 0.2
            }
        }.reduce(0,+) / Double(entries.count)
        
        return [
            ("Energy", avgEnergy, PenguColors.skyBlue),
            ("Productivity", avgProd, PenguColors.success),
            ("Sleep", avgSleep, Color(hex: "#8B5CF6")),
            ("Mood", moodScore, Color(hex: "#F59E0B"))
        ]
    }
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(metrics, id: \.label) { metric in
                HStack(spacing: 12) {
                    Text(metric.label)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                        .frame(width: 80, alignment: .leading)
                    
                    EnergyBar(value: metric.value, height: 10)
                    
                    Text("\(Int(metric.value * 100))%")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(metric.color)
                        .frame(width: 36, alignment: .trailing)
                }
            }
            
            if metrics.isEmpty {
                Text("Log days to see your life balance")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Entry Row Card
struct EntryRowCard: View {
    let entry: MoodEntry
    
    var body: some View {
        PenguCard(padding: 16) {
            HStack(spacing: 14) {
                Text(entry.mood.emoji)
                    .font(.system(size: 32))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(formattedDate(entry.date))
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 8) {
                        Label("\(entry.energy)", systemImage: "bolt.fill")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(PenguColors.skyBlue)
                        Label("\(entry.productivity)", systemImage: "chart.bar.fill")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(PenguColors.success)
                    }
                }
                
                Spacer()
                
                if !entry.tags.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(entry.tags.prefix(2), id: \.self) { tag in
                            Text(tag.rawValue)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(tag.color)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(tag.color.opacity(0.12))
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }
    
    func formattedDate(_ date: Date) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(date) { return "Today" }
        if cal.isDateInYesterday(date) { return "Yesterday" }
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: date)
    }
}
