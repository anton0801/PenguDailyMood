import SwiftUI
import Combine

class AuthViewModel: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var currentUser: User? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String = ""
    
    @AppStorage("savedUserData") private var savedUserData: Data = Data()
    @AppStorage("isLoggedInStored") private var isLoggedInStored: Bool = false
    
    init() {
        if isLoggedInStored, let user = try? JSONDecoder().decode(User.self, from: savedUserData) {
            self.currentUser = user
            self.isLoggedIn = true
        }
    }
    
    func loginAsDemo() {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.currentUser = User.demo
            self.isLoggedIn = true
            self.isLoggedInStored = true
            if let data = try? JSONEncoder().encode(User.demo) {
                self.savedUserData = data
            }
            self.isLoading = false
        }
    }
    
    func login(email: String, password: String) {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill all fields"
            return
        }
        guard email.contains("@") else {
            errorMessage = "Invalid email address"
            return
        }
        guard password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters"
            return
        }
        isLoading = true
        errorMessage = ""
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            let user = User(id: UUID().uuidString, name: email.components(separatedBy: "@").first?.capitalized ?? "User",
                           email: email, avatarColor: "#38BDF8", penguinMood: "happy",
                           joinDate: Date(), streakDays: 0, totalLogs: 0)
            self.currentUser = user
            self.isLoggedIn = true
            self.isLoggedInStored = true
            if let data = try? JSONEncoder().encode(user) {
                self.savedUserData = data
            }
            self.isLoading = false
        }
    }
    
    func register(name: String, email: String, password: String) {
        guard !name.isEmpty, !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill all fields"
            return
        }
        guard email.contains("@") else {
            errorMessage = "Invalid email address"
            return
        }
        guard password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters"
            return
        }
        isLoading = true
        errorMessage = ""
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            let user = User(id: UUID().uuidString, name: name, email: email,
                           avatarColor: "#38BDF8", penguinMood: "happy",
                           joinDate: Date(), streakDays: 0, totalLogs: 0)
            self.currentUser = user
            self.isLoggedIn = true
            self.isLoggedInStored = true
            if let data = try? JSONEncoder().encode(user) {
                self.savedUserData = data
            }
            self.isLoading = false
        }
    }
    
    func logout() {
        currentUser = nil
        isLoggedIn = false
        isLoggedInStored = false
        savedUserData = Data()
    }
    
    func deleteAccount() {
        logout()
    }
    
    func updateUser(_ user: User) {
        currentUser = user
        if let data = try? JSONEncoder().encode(user) {
            savedUserData = data
        }
    }
}
