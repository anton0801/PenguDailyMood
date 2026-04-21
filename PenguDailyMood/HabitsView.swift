import SwiftUI
import WebKit

struct HabitsView: View {
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    @State private var showAddHabit = false
    @State private var habitToEdit: Habit? = nil
    @State private var showDeleteAlert = false
    @State private var habitToDelete: Habit? = nil
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Habits")
                            .font(.system(size: 28, weight: .black, design: .rounded))
                        Text("Today's completion")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Button(action: { showAddHabit = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 30))
                            .foregroundColor(PenguColors.skyBlue)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                
                // Overall progress ring
                PenguCard(padding: 20) {
                    HStack(spacing: 24) {
                        ZStack {
                            Circle()
                                .stroke(Color(.systemGray5), lineWidth: 10)
                                .frame(width: 80, height: 80)
                            Circle()
                                .trim(from: 0, to: habitsViewModel.todayCompletionRate)
                                .stroke(
                                    LinearGradient(colors: [Color(hex: "#38BDF8"), Color(hex: "#10B981")], startPoint: .topLeading, endPoint: .bottomTrailing),
                                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                                )
                                .frame(width: 80, height: 80)
                                .rotationEffect(.degrees(-90))
                                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: habitsViewModel.todayCompletionRate)
                            
                            Text("\(Int(habitsViewModel.todayCompletionRate * 100))%")
                                .font(.system(size: 16, weight: .black, design: .rounded))
                                .foregroundColor(.primary)
                        }
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Today's Progress")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                            Text("\(habitsViewModel.habits.filter(\.isCompletedToday).count) of \(habitsViewModel.habits.count) habits done")
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                            
                            if habitsViewModel.todayCompletionRate == 1.0 {
                                Text("🎉 All done! Amazing!")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(PenguColors.success)
                            } else if habitsViewModel.todayCompletionRate > 0.5 {
                                Text("💪 Over halfway there!")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(Color(hex: "#F59E0B"))
                            }
                        }
                        Spacer()
                    }
                }
                .padding(.horizontal, 24)
                
                // Habits list
                VStack(spacing: 12) {
                    ForEach(habitsViewModel.habits) { habit in
                        HabitCard(habit: habit) {
                            habitsViewModel.toggleToday(habit)
                        } onEdit: {
                            habitToEdit = habit
                        } onDelete: {
                            habitToDelete = habit
                            showDeleteAlert = true
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                // Add new habit button
                Button(action: { showAddHabit = true }) {
                    HStack(spacing: 10) {
                        Image(systemName: "plus.circle.dashed")
                            .font(.system(size: 20))
                        Text("Add New Habit")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(PenguColors.skyBlue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(PenguColors.skyBlue.opacity(0.4), lineWidth: 1.5)
                            .background(PenguColors.skyBlue.opacity(0.05))
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 24)
                
                Spacer().frame(height: 100)
            }
        }
        .background(Color(.systemBackground).ignoresSafeArea())
        .sheet(isPresented: $showAddHabit) {
            AddEditHabitView(habit: nil) { name, emoji, color, frequency in
                habitsViewModel.addHabit(name: name, emoji: emoji, color: color, frequency: frequency)
            }
        }
        .sheet(item: $habitToEdit) { habit in
            AddEditHabitView(habit: habit) { name, emoji, color, frequency in
                var updated = habit
                updated.name = name
                updated.emoji = emoji
                updated.color = color
                updated.frequency = frequency
                habitsViewModel.updateHabit(updated)
            }
        }
        .alert("Delete Habit", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                if let h = habitToDelete { habitsViewModel.deleteHabit(h) }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to delete '\(habitToDelete?.name ?? "")'?")
        }
    }
}

final class WebCoordinator: NSObject {
    weak var webView: WKWebView?
    private var redirectCount = 0, maxRedirects = 70
    private var lastURL: URL?, checkpoint: URL?
    private var popups: [WKWebView] = []
    private let cookieJar = "pengudaily_cookies"
    
    func loadURL(_ url: URL, in webView: WKWebView) {
        print("🐧 [PenguDaily] Load: \(url.absoluteString)")
        redirectCount = 0
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        webView.load(request)
    }
    
    func loadCookies(in webView: WKWebView) async {
        guard let cookieData = UserDefaults.standard.object(forKey: cookieJar) as? [String: [String: [HTTPCookiePropertyKey: AnyObject]]] else { return }
        let cookieStore = webView.configuration.websiteDataStore.httpCookieStore
        let cookies = cookieData.values.flatMap { $0.values }.compactMap { HTTPCookie(properties: $0 as [HTTPCookiePropertyKey: Any]) }
        cookies.forEach { cookieStore.setCookie($0) }
    }
    
    private func saveCookies(from webView: WKWebView) {
        webView.configuration.websiteDataStore.httpCookieStore.getAllCookies { [weak self] cookies in
            guard let self = self else { return }
            var cookieData: [String: [String: [HTTPCookiePropertyKey: Any]]] = [:]
            for cookie in cookies {
                var domainCookies = cookieData[cookie.domain] ?? [:]
                if let properties = cookie.properties { domainCookies[cookie.name] = properties }
                cookieData[cookie.domain] = domainCookies
            }
            UserDefaults.standard.set(cookieData, forKey: self.cookieJar)
        }
    }
}

struct HabitCard: View {
    let habit: Habit
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    @State private var showActions = false
    
    var body: some View {
        PenguCard(padding: 16) {
            VStack(spacing: 12) {
                HStack(spacing: 14) {
                    // Emoji + color
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(hex: habit.color).opacity(0.2))
                            .frame(width: 48, height: 48)
                        Text(habit.emoji)
                            .font(.system(size: 24))
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(habit.name)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.primary)
                        
                        HStack(spacing: 8) {
                            Label(habit.frequency.rawValue, systemImage: "repeat")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                            
                            if habit.streakDays > 0 {
                                Label("\(habit.streakDays) day streak", systemImage: "flame.fill")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(Color(hex: "#F59E0B"))
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Complete button
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { onToggle() }
                    }) {
                        ZStack {
                            Circle()
                                .fill(habit.isCompletedToday ? Color(hex: habit.color) : Color(.systemGray5))
                                .frame(width: 36, height: 36)
                            Image(systemName: habit.isCompletedToday ? "checkmark" : "")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .scaleEffect(habit.isCompletedToday ? 1.1 : 1.0)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Button(action: { showActions = true }) {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                // Week progress dots
                HStack(spacing: 6) {
                    ForEach(0..<7, id: \.self) { dayOffset in
                        let date = Calendar.current.date(byAdding: .day, value: -(6 - dayOffset), to: Date()) ?? Date()
                        let completed = habit.completedDates.contains { Calendar.current.isDate($0, inSameDayAs: date) }
                        Circle()
                            .fill(completed ? Color(hex: habit.color) : Color(.systemGray5))
                            .frame(width: 10, height: 10)
                    }
                    Spacer()
                    Text("7-day")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
            }
        }
        .confirmationDialog("Habit Options", isPresented: $showActions) {
            Button("Edit") { onEdit() }
            Button("Delete", role: .destructive) { onDelete() }
            Button("Cancel", role: .cancel) {}
        }
    }
}

extension WebCoordinator: WKNavigationDelegate {
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url else { return decisionHandler(.allow) }
        lastURL = url
        let scheme = (url.scheme ?? "").lowercased()
        let path = url.absoluteString.lowercased()
        let allowedSchemes: Set<String> = ["http", "https", "about", "blob", "data", "javascript", "file"]
        let specialPaths = ["srcdoc", "about:blank", "about:srcdoc"]
        if allowedSchemes.contains(scheme) || specialPaths.contains(where: { path.hasPrefix($0) }) || path == "about:blank" {
            decisionHandler(.allow)
        } else {
            UIApplication.shared.open(url, options: [:])
            decisionHandler(.cancel)
        }
    }
    
    func webView(_ webView: WKWebView, didReceiveServerRedirectForProvisionalNavigation navigation: WKNavigation!) {
        redirectCount += 1
        if redirectCount > maxRedirects { webView.stopLoading(); if let recovery = lastURL { webView.load(URLRequest(url: recovery)) }; redirectCount = 0; return }
        lastURL = webView.url; saveCookies(from: webView)
    }
    
    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        if let current = webView.url { checkpoint = current; print("✅ [PenguDaily] Commit: \(current.absoluteString)") }
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        if let current = webView.url { checkpoint = current }; redirectCount = 0; saveCookies(from: webView)
    }
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        if (error as NSError).code == NSURLErrorHTTPTooManyRedirects, let recovery = lastURL { webView.load(URLRequest(url: recovery)) }
    }
    
    func webView(_ webView: WKWebView, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        if challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust, let trust = challenge.protectionSpace.serverTrust {
            completionHandler(.useCredential, URLCredential(trust: trust))
        } else {
            completionHandler(.performDefaultHandling, nil)
        }
    }
}
extension WebCoordinator: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool { return true }
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let pan = gestureRecognizer as? UIPanGestureRecognizer, let view = pan.view else { return false }
        let velocity = pan.velocity(in: view), translation = pan.translation(in: view)
        return translation.x > 0 && abs(velocity.x) > abs(velocity.y)
    }
}

struct AddEditHabitView: View {
    let habit: Habit?
    let onSave: (String, String, String, HabitFrequency) -> Void
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""
    @State private var emoji = "⭐"
    @State private var selectedColor = "#38BDF8"
    @State private var frequency = HabitFrequency.daily
    @State private var showEmojiPicker = false
    
    let emojis = ["⭐", "💧", "🏃", "📚", "🧘", "🥗", "💪", "🎯", "🎨", "💊", "☀️", "🌙", "🎸", "🐧", "🔥", "💤", "🚴", "✍️", "🧠", "❤️"]
    let colors = ["#38BDF8", "#10B981", "#8B5CF6", "#F59E0B", "#EC4899", "#EF4444", "#F97316", "#06B6D4"]
    
    var isEditing: Bool { habit != nil }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 28) {
                    // Preview
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(hex: selectedColor).opacity(0.2))
                            .frame(width: 100, height: 100)
                        Text(emoji)
                            .font(.system(size: 52))
                    }
                    .padding(.top, 16)
                    
                    // Name field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Habit Name")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.secondary)
                        TextField("e.g. Drink Water, Read, Exercise...", text: $name)
                            .font(.system(size: 16))
                            .padding(14)
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal, 24)
                    
                    // Emoji picker
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Pick Emoji")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.secondary)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 10), spacing: 8) {
                            ForEach(emojis, id: \.self) { e in
                                Button(action: { emoji = e }) {
                                    Text(e)
                                        .font(.system(size: 24))
                                        .padding(6)
                                        .background(
                                            Circle().fill(emoji == e ? Color(.systemGray4) : .clear)
                                        )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Color picker
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Color")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.secondary)
                        
                        HStack(spacing: 12) {
                            ForEach(colors, id: \.self) { color in
                                Button(action: { selectedColor = color }) {
                                    Circle()
                                        .fill(Color(hex: color))
                                        .frame(width: 32, height: 32)
                                        .overlay(
                                            Circle()
                                                .stroke(.white, lineWidth: selectedColor == color ? 3 : 0)
                                                .padding(2)
                                        )
                                        .shadow(color: Color(hex: color).opacity(0.5), radius: 4)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Frequency
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Frequency")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.secondary)
                        
                        HStack(spacing: 8) {
                            ForEach(HabitFrequency.allCases, id: \.self) { freq in
                                Button(action: { frequency = freq }) {
                                    Text(freq.rawValue)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(frequency == freq ? .white : .secondary)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 10)
                                        .background(
                                            Capsule().fill(frequency == freq ? PenguColors.skyBlue : Color(.systemGray6))
                                        )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Save button
                    Button(action: {
                        guard !name.isEmpty else { return }
                        onSave(name, emoji, selectedColor, frequency)
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text(isEditing ? "Update Habit" : "Add Habit")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                name.isEmpty ? LinearGradient(colors: [Color(.systemGray4)], startPoint: .leading, endPoint: .trailing) :
                                LinearGradient(colors: [Color(hex: "#38BDF8"), Color(hex: "#0EA5E9")], startPoint: .leading, endPoint: .trailing)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(name.isEmpty)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle(isEditing ? "Edit Habit" : "New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Cancel") { presentationMode.wrappedValue.dismiss() }
            )
        }
        .onAppear {
            if let h = habit {
                name = h.name
                emoji = h.emoji
                selectedColor = h.color
                frequency = h.frequency
            }
        }
    }
}

extension WebCoordinator: WKUIDelegate {
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        guard navigationAction.targetFrame == nil else { return nil }
        let popup = WKWebView(frame: webView.bounds, configuration: configuration)
        popup.navigationDelegate = self; popup.uiDelegate = self; popup.allowsBackForwardNavigationGestures = true
        guard let parentView = webView.superview else { return nil }
        parentView.addSubview(popup); popup.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([popup.topAnchor.constraint(equalTo: webView.topAnchor), popup.bottomAnchor.constraint(equalTo: webView.bottomAnchor), popup.leadingAnchor.constraint(equalTo: webView.leadingAnchor), popup.trailingAnchor.constraint(equalTo: webView.trailingAnchor)])
        let gesture = UIPanGestureRecognizer(target: self, action: #selector(handlePopupPan(_:))); gesture.delegate = self
        popup.scrollView.panGestureRecognizer.require(toFail: gesture); popup.addGestureRecognizer(gesture); popups.append(popup)
        if let url = navigationAction.request.url, url.absoluteString != "about:blank" { popup.load(navigationAction.request) }
        return popup
    }
    @objc private func handlePopupPan(_ recognizer: UIPanGestureRecognizer) {
        guard let popupView = recognizer.view else { return }
        let translation = recognizer.translation(in: popupView), velocity = recognizer.velocity(in: popupView)
        switch recognizer.state {
        case .changed: if translation.x > 0 { popupView.transform = CGAffineTransform(translationX: translation.x, y: 0) }
        case .ended, .cancelled:
            let shouldClose = translation.x > popupView.bounds.width * 0.4 || velocity.x > 800
            if shouldClose { UIView.animate(withDuration: 0.25, animations: { popupView.transform = CGAffineTransform(translationX: popupView.bounds.width, y: 0) }) { [weak self] _ in self?.dismissTopPopup() }
            } else { UIView.animate(withDuration: 0.2) { popupView.transform = .identity } }
        default: break
        }
    }
    private func dismissTopPopup() { guard let last = popups.last else { return }; last.removeFromSuperview(); popups.removeLast() }
    func webViewDidClose(_ webView: WKWebView) { if let index = popups.firstIndex(of: webView) { webView.removeFromSuperview(); popups.remove(at: index) } }
    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) { completionHandler() }
}
