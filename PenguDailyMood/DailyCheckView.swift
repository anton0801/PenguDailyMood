import SwiftUI

struct DailyCheckView: View {
    @EnvironmentObject var moodViewModel: MoodViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var step = 0
    @State private var entry = MoodEntry.empty()
    @State private var showSuccess = false
    
    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            
            if showSuccess {
                CheckSuccessView(entry: entry) {
                    presentationMode.wrappedValue.dismiss()
                }
            } else {
                VStack(spacing: 0) {
                    // Progress header
                    VStack(spacing: 16) {
                        HStack {
                            Button(action: { presentationMode.wrappedValue.dismiss() }) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.secondary)
                                    .padding(10)
                                    .background(Circle().fill(Color(.systemGray6)))
                            }
                            Spacer()
                            Text("Step \(step + 1) of 3")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        
                        // Progress bar
                        HStack(spacing: 6) {
                            ForEach(0..<3, id: \.self) { i in
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(i <= step ? PenguColors.skyBlue : Color(.systemGray5))
                                    .frame(height: 6)
                                    .animation(.spring(response: 0.4), value: step)
                            }
                        }
                    }
                    .padding(20)
                    
                    // Step content
                    Group {
                        if step == 0 {
                            EnergyStepView(energy: $entry.energy, productivity: $entry.productivity)
                        } else if step == 1 {
                            MoodStepView(mood: $entry.mood, sleepHours: $entry.sleepHours)
                        } else {
                            ReasonsStepView(reasons: $entry.reasons, tags: $entry.tags)
                        }
                    }
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: step)
                    
                    Spacer()
                    
                    // Navigation buttons
                    HStack(spacing: 12) {
                        if step > 0 {
                            Button(action: {
                                withAnimation { step -= 1 }
                            }) {
                                HStack {
                                    Image(systemName: "arrow.left")
                                    Text("Back")
                                }
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(PenguColors.skyBlue)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 14)
                                .background(PenguColors.skyBlue.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                        }
                        
                        Button(action: {
                            if step < 2 {
                                withAnimation { step += 1 }
                            } else {
                                saveEntry()
                            }
                        }) {
                            HStack {
                                Text(step == 2 ? "Save" : "Next")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                Image(systemName: step == 2 ? "checkmark" : "arrow.right")
                                    .font(.system(size: 14, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 14)
                            .frame(maxWidth: .infinity)
                            .background(LinearGradient(colors: [Color(hex: "#38BDF8"), Color(hex: "#0EA5E9")], startPoint: .leading, endPoint: .trailing))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding(20)
                }
            }
        }
        .onAppear {
            if let today = moodViewModel.todayEntry {
                entry = today
            }
        }
    }
    
    func saveEntry() {
        entry.date = Date()
        moodViewModel.saveEntry(entry)
        withAnimation { showSuccess = true }
    }
}


struct UnavailableView: View {
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.ignoresSafeArea()
                Image("issues_bg")
                    .resizable().scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .ignoresSafeArea()
                    .blur(radius: 2)
                    .opacity(0.8)
                
                Image("issues_dialog")
                    .resizable()
                    .frame(width: 250, height: 220)
            }
        }
        .ignoresSafeArea()
    }
}


// MARK: - Energy Step
struct EnergyStepView: View {
    @Binding var energy: Int
    @Binding var productivity: Int
    
    var energyEmoji: String {
        switch energy {
        case 1...3: return "😴"
        case 4...5: return "😐"
        case 6...7: return "🙂"
        case 8...9: return "😊"
        default: return "🤩"
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                VStack(spacing: 12) {
                    Text(energyEmoji)
                        .font(.system(size: 64))
                        .animation(.spring(response: 0.3), value: energy)
                    
                    Text("Energy Level")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                    Text("How energized do you feel today?")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                // Energy slider
                VStack(spacing: 16) {
                    Text("\(energy)")
                        .font(.system(size: 56, weight: .black, design: .rounded))
                        .foregroundColor(energyColor(energy))
                        .animation(.spring(response: 0.3), value: energy)
                    
                    EnergySlider(value: $energy, range: 1...10)
                    
                    HStack {
                        Text("Drained")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("Full Power")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 24)
                
                Divider().padding(.horizontal, 24)
                
                VStack(spacing: 16) {
                    HStack {
                        Text("💼 Productivity")
                            .font(.system(size: 16, weight: .bold))
                        Spacer()
                        Text("\(productivity)/10")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(PenguColors.skyBlue)
                    }
                    EnergySlider(value: $productivity, range: 1...10)
                }
                .padding(.horizontal, 24)
            }
            .padding(.vertical, 16)
        }
    }
    
    func energyColor(_ val: Int) -> Color {
        if val <= 3 { return Color(hex: "#EF4444") }
        if val <= 6 { return Color(hex: "#F59E0B") }
        return Color(hex: "#10B981")
    }
}

struct EnergySlider: View {
    @Binding var value: Int
    let range: ClosedRange<Int>
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Track
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.systemGray5))
                    .frame(height: 16)
                
                // Fill
                RoundedRectangle(cornerRadius: 8)
                    .fill(LinearGradient(
                        colors: [Color(hex: "#EF4444"), Color(hex: "#F59E0B"), Color(hex: "#10B981")],
                        startPoint: .leading, endPoint: .trailing
                    ))
                    .frame(width: geo.size.width * CGFloat(value - range.lowerBound) / CGFloat(range.upperBound - range.lowerBound), height: 16)
                
                // Thumb
                Circle()
                    .fill(.white)
                    .frame(width: 28, height: 28)
                    .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                    .offset(x: geo.size.width * CGFloat(value - range.lowerBound) / CGFloat(range.upperBound - range.lowerBound) - 14)
                    .gesture(
                        DragGesture()
                            .onChanged { drag in
                                let newValue = Int((drag.location.x / geo.size.width) * CGFloat(range.upperBound - range.lowerBound) + CGFloat(range.lowerBound))
                                value = max(range.lowerBound, min(range.upperBound, newValue))
                            }
                    )
            }
        }
        .frame(height: 28)
    }
}

// MARK: - Mood Step
struct MoodStepView: View {
    @Binding var mood: MoodType
    @Binding var sleepHours: Double
    
    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                VStack(spacing: 8) {
                    Text("Your Mood")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                    Text("How are you feeling overall?")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                // Mood grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(MoodType.allCases, id: \.self) { moodType in
                        MoodOptionButton(moodType: moodType, selected: mood == moodType) {
                            withAnimation(.spring(response: 0.3)) { mood = moodType }
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                Divider().padding(.horizontal, 24)
                
                // Sleep hours
                VStack(spacing: 12) {
                    HStack {
                        Text("💤 Sleep Last Night")
                            .font(.system(size: 16, weight: .bold))
                        Spacer()
                        Text(String(format: "%.1f hrs", sleepHours))
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(PenguColors.skyBlue)
                    }
                    
                    HStack(spacing: 8) {
                        ForEach([4.0, 5.0, 6.0, 7.0, 7.5, 8.0, 9.0, 10.0], id: \.self) { hours in
                            Button(action: { withAnimation { sleepHours = hours } }) {
                                Text(hours == Double(Int(hours)) ? "\(Int(hours))h" : "\(hours)h")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(sleepHours == hours ? .white : .secondary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule().fill(sleepHours == hours ? PenguColors.skyBlue : Color(.systemGray6))
                                    )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
                .padding(.horizontal, 24)
            }
            .padding(.vertical, 16)
        }
    }
}

struct MoodOptionButton: View {
    let moodType: MoodType
    let selected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(moodType.emoji)
                    .font(.system(size: 36))
                Text(moodType.label)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(selected ? .white : .primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(selected ? moodType.color : Color(.systemGray6))
                    .shadow(color: selected ? moodType.color.opacity(0.4) : .clear, radius: 8, y: 3)
            )
            .scaleEffect(selected ? 1.05 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Reasons Step
struct ReasonsStepView: View {
    @Binding var reasons: [MoodReason]
    @Binding var tags: [DayTag]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                VStack(spacing: 8) {
                    Text("What Shaped Today?")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                    Text("Select all that influenced you")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                // Reasons
                VStack(alignment: .leading, spacing: 12) {
                    Text("Reasons")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 24)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(MoodReason.allCases, id: \.self) { reason in
                            ReasonChip(reason: reason, selected: reasons.contains(reason)) {
                                if reasons.contains(reason) {
                                    reasons.removeAll { $0 == reason }
                                } else {
                                    reasons.append(reason)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
                
                Divider().padding(.horizontal, 24)
                
                // Tags
                VStack(alignment: .leading, spacing: 12) {
                    Text("Day Type")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 24)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(DayTag.allCases, id: \.self) { tag in
                            TagChip(tag: tag, selected: tags.contains(tag)) {
                                if tags.contains(tag) {
                                    tags.removeAll { $0 == tag }
                                } else {
                                    tags.append(tag)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.vertical, 16)
        }
    }
}

struct ReasonChip: View {
    let reason: MoodReason
    let selected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: { withAnimation(.spring(response: 0.2)) { action() } }) {
            VStack(spacing: 4) {
                Text(reason.emoji)
                    .font(.system(size: 22))
                Text(reason.rawValue)
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(selected ? PenguColors.skyBlue : .secondary)
            }
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(selected ? PenguColors.skyBlue.opacity(0.12) : Color(.systemGray6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(selected ? PenguColors.skyBlue : .clear, lineWidth: 1.5)
                    )
            )
            .scaleEffect(selected ? 1.05 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TagChip: View {
    let tag: DayTag
    let selected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: { withAnimation(.spring(response: 0.2)) { action() } }) {
            Text(tag.rawValue)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(selected ? .white : .secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(selected ? tag.color : Color(.systemGray6))
                )
                .scaleEffect(selected ? 1.05 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Check Success
struct CheckSuccessView: View {
    let entry: MoodEntry
    let onDone: () -> Void
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(PenguColors.success.opacity(0.1))
                    .frame(width: 160, height: 160)
                PenguinView(mood: "amazing", size: 120)
            }
            .scaleEffect(scale)
            .opacity(opacity)
            
            VStack(spacing: 8) {
                Text("Logged! 🎉")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                Text("Great job checking in today!")
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
            }
            .scaleEffect(scale)
            .opacity(opacity)
            
            HStack(spacing: 20) {
                VStack {
                    Text("\(entry.energy)")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(PenguColors.skyBlue)
                    Text("Energy")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                VStack {
                    Text(entry.mood.emoji)
                        .font(.system(size: 28))
                    Text("Mood")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                VStack {
                    Text("\(entry.productivity)")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(PenguColors.success)
                    Text("Productivity")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 40)
            .opacity(opacity)
            
            Spacer()
            
            Button(action: onDone) {
                Text("Done")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(LinearGradient(colors: [Color(hex: "#38BDF8"), Color(hex: "#0EA5E9")], startPoint: .leading, endPoint: .trailing))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}
