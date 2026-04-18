import SwiftUI

class HabitsViewModel: ObservableObject {
    @Published var habits: [Habit] = []
    
    @AppStorage("habitsData") private var habitsData: Data = Data()
    
    init() {
        loadHabits()
        if habits.isEmpty {
            habits = Habit.defaults
            saveHabits()
        }
    }
    
    func addHabit(name: String, emoji: String, color: String, frequency: HabitFrequency) {
        guard !name.isEmpty else { return }
        let habit = Habit(name: name, emoji: emoji, color: color, frequency: frequency,
                         completedDates: [], createdDate: Date(), streakDays: 0)
        habits.append(habit)
        saveHabits()
    }
    
    func toggleToday(_ habit: Habit) {
        guard let idx = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        let calendar = Calendar.current
        if habits[idx].isCompletedToday {
            habits[idx].completedDates.removeAll { calendar.isDateInToday($0) }
        } else {
            habits[idx].completedDates.append(Date())
        }
        recalculateStreak(for: idx)
        saveHabits()
    }
    
    func deleteHabit(_ habit: Habit) {
        habits.removeAll { $0.id == habit.id }
        saveHabits()
    }
    
    func updateHabit(_ habit: Habit) {
        guard let idx = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[idx] = habit
        saveHabits()
    }
    
    private func recalculateStreak(for idx: Int) {
        let calendar = Calendar.current
        var streak = 0
        var checkDate = Date()
        while true {
            if habits[idx].completedDates.contains(where: { calendar.isDate($0, inSameDayAs: checkDate) }) {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
            } else {
                break
            }
        }
        habits[idx].streakDays = streak
    }
    
    var todayCompletionRate: Double {
        guard !habits.isEmpty else { return 0 }
        let completed = habits.filter(\.isCompletedToday).count
        return Double(completed) / Double(habits.count)
    }
    
    private func saveHabits() {
        if let data = try? JSONEncoder().encode(habits) {
            habitsData = data
        }
    }
    
    private func loadHabits() {
        if let decoded = try? JSONDecoder().decode([Habit].self, from: habitsData) {
            habits = decoded
        }
    }
}
