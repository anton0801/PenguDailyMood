import SwiftUI

// MARK: - Daily Log View
struct DailyLogView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var noteText = ""
    @State private var selectedTags: [DayTag] = []
    @State private var showSaved = false
    @State private var autoSummary = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("📝")
                            .font(.system(size: 48))
                        Text("Daily Log")
                            .font(.system(size: 24, weight: .black, design: .rounded))
                        Text(formattedDate)
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    
                    // Note input
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Your Day in Words", systemImage: "pencil.line")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.secondary)
                        
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemGray6))
                                .frame(minHeight: 140)
                            
                            if noteText.isEmpty {
                                Text("What happened today? How did it go?...")
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(.systemGray3))
                                    .padding(14)
                            }
                            
                            TextEditor(text: $noteText)
                                .font(.system(size: 15))
                                .padding(10)
                                .background(.clear)
                                .frame(minHeight: 140)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Tags
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Day Tags", systemImage: "tag.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.secondary)
                        
                        FlowLayout(spacing: 8) {
                            ForEach(DayTag.allCases, id: \.self) { tag in
                                Button(action: {
                                    withAnimation(.spring(response: 0.2)) {
                                        if selectedTags.contains(tag) {
                                            selectedTags.removeAll { $0 == tag }
                                        } else {
                                            selectedTags.append(tag)
                                        }
                                    }
                                }) {
                                    HStack(spacing: 4) {
                                        Circle()
                                            .fill(tag.color)
                                            .frame(width: 8, height: 8)
                                        Text(tag.rawValue)
                                            .font(.system(size: 13, weight: .bold))
                                    }
                                    .foregroundColor(selectedTags.contains(tag) ? .white : .primary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(selectedTags.contains(tag) ? tag.color : Color(.systemGray6))
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Auto analysis
                    if !noteText.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Auto Analysis", systemImage: "sparkles")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(PenguColors.skyBlue)
                            
                            Text(generateSummary())
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(PenguColors.skyBlue.opacity(0.08))
                                )
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    // Save button
                    Button(action: saveLog) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text(showSaved ? "Saved! ✓" : "Save Log")
                        }
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(colors: showSaved ? [PenguColors.success, PenguColors.success] :
                                [Color(hex: "#38BDF8"), Color(hex: "#0EA5E9")],
                                          startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
            .navigationBarItems(
                trailing: Button(action: { presentationMode.wrappedValue.dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.secondary)
                }
            )
        }
        .onAppear {
            if let today = moodViewModel.todayEntry {
                noteText = today.note
                selectedTags = today.tags
            }
        }
    }
    
    var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .full
        return f.string(from: Date())
    }
    
    func generateSummary() -> String {
        let words = noteText.lowercased()
        if words.contains("tired") || words.contains("exhausted") || words.contains("sleep") {
            return "💤 Sounds like rest was a theme today. Make sure to prioritize sleep tonight!"
        } else if words.contains("great") || words.contains("amazing") || words.contains("happy") {
            return "🎉 What a positive day! Your penguin is proud of you."
        } else if words.contains("stress") || words.contains("busy") || words.contains("overwhelm") {
            return "🧘 Tough day? Try 5 minutes of deep breathing before bed."
        } else if words.contains("work") || words.contains("project") || words.contains("meeting") {
            return "💼 Busy work day! Remember to balance with some rest time."
        }
        return "📊 Keep logging — patterns will emerge over time!"
    }
    
    func saveLog() {
        var entry = moodViewModel.todayEntry ?? MoodEntry.empty()
        entry.note = noteText
        entry.tags = selectedTags
        entry.date = Date()
        moodViewModel.saveEntry(entry)
        withAnimation { showSaved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            presentationMode.wrappedValue.dismiss()
        }
    }
}

// MARK: - Quick Check View
struct QuickCheckView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedMood: MoodType = .neutral
    @State private var energy: Int = 5
    @State private var saved = false
    
    var body: some View {
        VStack(spacing: 28) {
            // Handle
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(.systemGray4))
                .frame(width: 40, height: 5)
                .padding(.top, 12)
            
            Text("⚡ Quick Check")
                .font(.system(size: 22, weight: .black, design: .rounded))
            
            // Mood row
            VStack(spacing: 12) {
                Text("Mood")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.secondary)
                
                HStack(spacing: 12) {
                    ForEach([MoodType.amazing, .happy, .neutral, .tired, .stressed, .sad], id: \.self) { mood in
                        Button(action: { withAnimation { selectedMood = mood } }) {
                            Text(mood.emoji)
                                .font(.system(size: 32))
                                .scaleEffect(selectedMood == mood ? 1.3 : 1.0)
                                .padding(8)
                                .background(
                                    Circle().fill(selectedMood == mood ? mood.color.opacity(0.15) : .clear)
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            
            // Energy
            VStack(spacing: 12) {
                HStack {
                    Text("Energy")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(energy)/10")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(PenguColors.skyBlue)
                }
                .padding(.horizontal, 32)
                
                HStack(spacing: 8) {
                    ForEach(1...10, id: \.self) { i in
                        Button(action: { withAnimation { energy = i } }) {
                            Text("\(i)")
                                .font(.system(size: 14, weight: .bold))
                                .frame(width: 28, height: 28)
                                .foregroundColor(energy >= i ? .white : .secondary)
                                .background(
                                    Circle().fill(energy >= i ? PenguColors.skyBlue : Color(.systemGray5))
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 16)
            }
            
            // Save button
            Button(action: {
                var entry = moodViewModel.todayEntry ?? MoodEntry.empty()
                entry.mood = selectedMood
                entry.energy = energy
                entry.date = Date()
                moodViewModel.saveEntry(entry)
                withAnimation { saved = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    presentationMode.wrappedValue.dismiss()
                }
            }) {
                Text(saved ? "Saved! ✓" : "Quick Save")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(colors: saved ? [PenguColors.success, PenguColors.success] :
                            [Color(hex: "#38BDF8"), Color(hex: "#0EA5E9")], startPoint: .leading, endPoint: .trailing)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal, 24)
            
            Spacer()
        }
        .onAppear {
            if let today = moodViewModel.todayEntry {
                selectedMood = today.mood
                energy = today.energy
            }
        }
    }
}

// MARK: - FlowLayout
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var rows: [[LayoutSubview]] = [[]]
        var currentRowWidth: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentRowWidth + size.width > maxWidth && !rows[rows.count - 1].isEmpty {
                rows.append([subview])
                currentRowWidth = size.width + spacing
            } else {
                rows[rows.count - 1].append(subview)
                currentRowWidth += size.width + spacing
            }
        }
        
        var totalHeight: CGFloat = 0
        for row in rows {
            let rowHeight = row.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
            totalHeight += rowHeight + spacing
        }
        return CGSize(width: maxWidth, height: max(0, totalHeight - spacing))
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var rows: [[LayoutSubview]] = [[]]
        var currentRowWidth: CGFloat = 0
        let maxWidth = bounds.width
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentRowWidth + size.width > maxWidth && !rows[rows.count - 1].isEmpty {
                rows.append([subview])
                currentRowWidth = size.width + spacing
            } else {
                rows[rows.count - 1].append(subview)
                currentRowWidth += size.width + spacing
            }
        }
        
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            let rowHeight = row.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
            for subview in row {
                let size = subview.sizeThatFits(.unspecified)
                subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += rowHeight + spacing
        }
    }
}
