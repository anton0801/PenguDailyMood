import SwiftUI

// MARK: - Profile View
struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var moodViewModel: MoodViewModel
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    @State private var showSettings = false
    @State private var showCharacterCustomizer = false
    @State private var showReminders = false
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Header gradient
                ZStack {
                    LinearGradient(
                        colors: [Color(hex: "#0C1A2E"), Color(hex: "#0F2744")],
                        startPoint: .top, endPoint: .bottom
                    )
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 0))
                    
                    VStack(spacing: 12) {
                        PenguinView(mood: authViewModel.currentUser?.penguinMood ?? "happy", size: 90)
                        
                        VStack(spacing: 4) {
                            Text(authViewModel.currentUser?.name ?? "Penguin")
                                .font(.system(size: 22, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                            Text(authViewModel.currentUser?.email ?? "")
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                    .padding(.top, 50)
                }
                .ignoresSafeArea(edges: .top)
                .padding(.top, -60)
                
                // Stats row
                PenguCard(padding: 20) {
                    HStack(spacing: 0) {
                        ProfileStatItem(value: "\(moodViewModel.entries.count)", label: "Days Logged", icon: "calendar")
                        Divider().frame(height: 40)
                        ProfileStatItem(value: "\(moodViewModel.streakDays)🔥", label: "Day Streak", icon: "flame.fill")
                        Divider().frame(height: 40)
                        ProfileStatItem(value: "\(habitsViewModel.habits.count)", label: "Habits", icon: "checkmark.circle")
                    }
                }
                .padding(.horizontal, 24)
                
                // Menu items
                VStack(spacing: 2) {
                    ProfileMenuSection(title: "My Pengu") {
                        ProfileMenuRow(icon: "🐧", title: "Customize Penguin", color: PenguColors.skyBlue) {
                            showCharacterCustomizer = true
                        }
                        ProfileMenuRow(icon: "🔔", title: "Reminders", color: Color(hex: "#F59E0B")) {
                            showReminders = true
                        }
                    }
                    
                    ProfileMenuSection(title: "App") {
                        ProfileMenuRow(icon: "⚙️", title: "Settings", color: Color(hex: "#8B5CF6")) {
                            showSettings = true
                        }
                        ProfileMenuRow(icon: "📊", title: "Export Data", color: PenguColors.success) {
                            exportData()
                        }
                    }
                    
                    ProfileMenuSection(title: "Account") {
                        ProfileMenuRow(icon: "🚪", title: "Log Out", color: Color(hex: "#F97316")) {
                            authViewModel.logout()
                        }
                        ProfileMenuRow(icon: "🗑️", title: "Delete Account", color: Color(hex: "#EF4444"), isDestructive: true) {
                            showDeleteAlert()
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer().frame(height: 100)
            }
        }
        .background(Color(.systemBackground).ignoresSafeArea())
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showCharacterCustomizer) {
            CharacterCustomizerView()
        }
        .sheet(isPresented: $showReminders) {
            RemindersView()
        }
    }
    
    func exportData() {
        let entries = moodViewModel.entries
        var csv = "Date,Energy,Mood,Productivity,Sleep,Note\n"
        let df = DateFormatter(); df.dateStyle = .short
        for e in entries {
            csv += "\(df.string(from: e.date)),\(e.energy),\(e.mood.rawValue),\(e.productivity),\(e.sleepHours),\"\(e.note)\"\n"
        }
        let activityVC = UIActivityViewController(activityItems: [csv], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
    
    func showDeleteAlert() {
        let alert = UIAlertController(title: "Delete Account", message: "This will permanently delete all your data. This action cannot be undone.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in
            authViewModel.deleteAccount()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(alert, animated: true)
        }
    }
}

struct ProfileStatItem: View {
    let value: String
    let label: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(.primary)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct ProfileMenuSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
                .padding(.horizontal, 4)
                .padding(.top, 16)
            
            VStack(spacing: 2) {
                content
            }
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
        }
    }
}

struct ProfileMenuRow: View {
    let icon: String
    let title: String
    let color: Color
    var isDestructive: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color.opacity(0.15))
                        .frame(width: 36, height: 36)
                    Text(icon)
                        .font(.system(size: 18))
                }
                
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(isDestructive ? Color(hex: "#EF4444") : .primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(.systemGray4))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var notificationsManager: NotificationsManager
    @Environment(\.presentationMode) var presentationMode
    @State private var showDeleteAlert = false
    @State private var saveConfirmation = false
    
    var body: some View {
        NavigationView {
            Form {
                // Appearance
                Section {
                    HStack {
                        Label("Theme", systemImage: "paintbrush.fill")
                        Spacer()
                        Picker("", selection: $appState.appTheme) {
                            Text("System").tag("system")
                            Text("Light").tag("light")
                            Text("Dark").tag("dark")
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 180)
                    }
                    
                    HStack {
                        Label("Accent Color", systemImage: "circle.hexagongrid.fill")
                        Spacer()
                        HStack(spacing: 8) {
                            ForEach(["blue", "purple", "mint", "coral", "pink"], id: \.self) { name in
                                Button(action: {
                                    withAnimation { appState.accentColorName = name }
                                }) {
                                    Circle()
                                        .fill(colorForName(name))
                                        .frame(width: 24, height: 24)
                                        .overlay(
                                            Circle()
                                                .stroke(.white, lineWidth: appState.accentColorName == name ? 2 : 0)
                                                .padding(2)
                                        )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                } header: {
                    Text("Appearance")
                }
                
                // Notifications
                Section {
                    Toggle(isOn: $notificationsManager.notificationsEnabled) {
                        Label("Daily Reminder", systemImage: "bell.fill")
                    }
                    .onChange(of: notificationsManager.notificationsEnabled) { enabled in
                        if enabled {
                            notificationsManager.requestPermission { granted in
                                if !granted { notificationsManager.notificationsEnabled = false }
                            }
                        }
                    }
                    
                    if notificationsManager.notificationsEnabled {
                        HStack {
                            Label("Reminder Time", systemImage: "clock.fill")
                            Spacer()
                            DatePicker(
                                "",
                                selection: reminderTimeBinding,
                                displayedComponents: .hourAndMinute
                            )
                            .labelsHidden()
                            .onChange(of: reminderTimeBinding.wrappedValue) { _ in
                                notificationsManager.scheduleReminder()
                            }
                        }
                    }
                } header: {
                    Text("Notifications")
                }
                
                // Data
                Section {
                    Button(action: {
                        UserDefaults.standard.synchronize()
                        withAnimation { saveConfirmation = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { saveConfirmation = false }
                    }) {
                        HStack {
                            Label(saveConfirmation ? "Data Saved ✓" : "Save All Data", systemImage: saveConfirmation ? "checkmark.circle.fill" : "square.and.arrow.down")
                            Spacer()
                        }
                        .foregroundColor(saveConfirmation ? PenguColors.success : .primary)
                    }
                } header: {
                    Text("Data")
                }
                
                // Account
                Section {
                    Button(action: { authViewModel.logout() }) {
                        HStack {
                            Label("Log Out", systemImage: "rectangle.portrait.and.arrow.right")
                            Spacer()
                        }
                        .foregroundColor(Color(hex: "#F97316"))
                    }
                    
                    Button(action: { showDeleteAlert = true }) {
                        HStack {
                            Label("Delete Account", systemImage: "trash.fill")
                            Spacer()
                        }
                        .foregroundColor(Color(hex: "#EF4444"))
                    }
                } header: {
                    Text("Account")
                }
                
                // About
                Section {
                    HStack {
                        Label("Version", systemImage: "info.circle")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Label("Developer", systemImage: "hammer.fill")
                        Spacer()
                        Text("Wave Studio")
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("About")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Done") { presentationMode.wrappedValue.dismiss() }
            )
            .alert("Delete Account", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) { authViewModel.deleteAccount() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("All your data will be permanently deleted. This cannot be undone.")
            }
        }
    }
    
    var reminderTimeBinding: Binding<Date> {
        Binding(
            get: {
                var comps = DateComponents()
                comps.hour = notificationsManager.reminderHour
                comps.minute = notificationsManager.reminderMinute
                return Calendar.current.date(from: comps) ?? Date()
            },
            set: { date in
                let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
                notificationsManager.updateReminderTime(hour: comps.hour ?? 21, minute: comps.minute ?? 0)
            }
        )
    }
    
    func colorForName(_ name: String) -> Color {
        switch name {
        case "purple": return Color(hex: "#8B5CF6")
        case "mint": return Color(hex: "#10B981")
        case "coral": return Color(hex: "#F97316")
        case "pink": return Color(hex: "#EC4899")
        default: return Color(hex: "#38BDF8")
        }
    }
}

// MARK: - Character Customizer View
struct CharacterCustomizerView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedMood = "happy"
    @State private var saved = false
    
    let moods = ["happy", "amazing", "neutral", "tired", "stressed", "sad"]
    let moodEmojis = ["happy": "😊", "amazing": "🤩", "neutral": "😐", "tired": "😴", "stressed": "😤", "sad": "😢"]
    let moodLabels = ["happy": "Happy", "amazing": "Amazing", "neutral": "Chill", "tired": "Tired", "stressed": "Stressed", "sad": "Sad"]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 32) {
                    // Penguin preview
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(colors: [Color(hex: "#38BDF8").opacity(0.2), .clear],
                                               center: .center, startRadius: 0, endRadius: 100)
                            )
                            .frame(width: 200, height: 200)
                        
                        PenguinView(mood: selectedMood, size: 150)
                    }
                    .padding(.top, 20)
                    
                    // Mood selector
                    VStack(spacing: 12) {
                        Text("Choose Your Penguin's Mood")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(moods, id: \.self) { mood in
                                Button(action: { withAnimation(.spring(response: 0.3)) { selectedMood = mood } }) {
                                    VStack(spacing: 6) {
                                        Text(moodEmojis[mood] ?? "😊")
                                            .font(.system(size: 28))
                                        Text(moodLabels[mood] ?? mood)
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(selectedMood == mood ? PenguColors.skyBlue : .secondary)
                                    }
                                    .padding(.vertical, 14)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14)
                                            .fill(selectedMood == mood ? PenguColors.skyBlue.opacity(0.12) : Color(.systemGray6))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 14)
                                                    .stroke(selectedMood == mood ? PenguColors.skyBlue : .clear, lineWidth: 1.5)
                                            )
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    // Save button
                    Button(action: {
                        if var user = authViewModel.currentUser {
                            user.penguinMood = selectedMood
                            authViewModel.updateUser(user)
                        }
                        withAnimation { saved = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: saved ? "checkmark.circle.fill" : "paintbrush.fill")
                            Text(saved ? "Saved!" : "Apply Look")
                        }
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            saved ? LinearGradient(colors: [PenguColors.success], startPoint: .leading, endPoint: .trailing) :
                            LinearGradient(colors: [Color(hex: "#38BDF8"), Color(hex: "#0EA5E9")], startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Customize Penguin 🐧")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Cancel") { presentationMode.wrappedValue.dismiss() })
        }
        .onAppear {
            selectedMood = authViewModel.currentUser?.penguinMood ?? "happy"
        }
    }
}

// MARK: - Reminders View
struct RemindersView: View {
    @EnvironmentObject var notificationsManager: NotificationsManager
    @Environment(\.presentationMode) var presentationMode
    @State private var reminderTime = Date()
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    Toggle(isOn: $notificationsManager.notificationsEnabled) {
                        Label("Enable Reminders", systemImage: "bell.badge.fill")
                    }
                    .onChange(of: notificationsManager.notificationsEnabled) { enabled in
                        if enabled {
                            notificationsManager.requestPermission { granted in
                                if !granted {
                                    notificationsManager.notificationsEnabled = false
                                }
                            }
                        } else {
                            notificationsManager.cancelAll()
                        }
                    }
                } header: {
                    Text("Daily Check-In Reminder")
                } footer: {
                    Text("Pengu will remind you to log your mood each day at the chosen time.")
                }
                
                if notificationsManager.notificationsEnabled {
                    Section {
                        DatePicker(
                            "Reminder Time",
                            selection: reminderBinding,
                            displayedComponents: .hourAndMinute
                        )
                        .onChange(of: reminderBinding.wrappedValue) { _ in
                            notificationsManager.scheduleReminder()
                        }
                    } header: {
                        Text("Schedule")
                    }
                    
                    Section {
                        Button(action: {
                            notificationsManager.scheduleReminder()
                        }) {
                            HStack {
                                Image(systemName: "bell.fill")
                                    .foregroundColor(PenguColors.skyBlue)
                                Text("Send Test Notification")
                                    .foregroundColor(PenguColors.skyBlue)
                            }
                        }
                    }
                }
                
                if !notificationsManager.permissionGranted && notificationsManager.notificationsEnabled {
                    Section {
                        HStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(Color(hex: "#F59E0B"))
                            Text("Please enable notifications in iOS Settings to receive reminders.")
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                        }
                        
                        Button(action: {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }) {
                            Text("Open iOS Settings")
                                .foregroundColor(PenguColors.skyBlue)
                        }
                    }
                }
            }
            .navigationTitle("Reminders 🔔")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Done") { presentationMode.wrappedValue.dismiss() })
        }
    }
    
    var reminderBinding: Binding<Date> {
        Binding(
            get: {
                var comps = DateComponents()
                comps.hour = notificationsManager.reminderHour
                comps.minute = notificationsManager.reminderMinute
                return Calendar.current.date(from: comps) ?? Date()
            },
            set: { date in
                let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
                notificationsManager.updateReminderTime(hour: comps.hour ?? 21, minute: comps.minute ?? 0)
            }
        )
    }
}
