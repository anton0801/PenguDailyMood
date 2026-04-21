import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showRegister = false
    @State private var penguinBounce = false
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            backgroundGradient
            SnowOverlay()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 8) {
                        PenguinView(mood: "happy", size: 100)
                            .offset(y: penguinBounce ? -5 : 5)
                            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: penguinBounce)
                            .onAppear { penguinBounce = true }
                        
                        Text("Welcome Back!")
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Your penguin missed you 🐧")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.white.opacity(0.7))
                    }
                    .padding(.top, 60)
                    .padding(.bottom, 32)
                    
                    // Login Card
                    VStack(spacing: 20) {
                        // Demo Button - PROMINENT
                        VStack(spacing: 8) {
                            Button(action: { authViewModel.loginAsDemo() }) {
                                HStack(spacing: 10) {
                                    Text("🐧")
                                        .font(.system(size: 24))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Try Demo Account")
                                            .font(.system(size: 16, weight: .bold, design: .rounded))
                                            .foregroundColor(Color(hex: "#0C1A2E"))
                                        Text("No signup needed • Full access")
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundColor(Color(hex: "#0C1A2E").opacity(0.7))
                                    }
                                    Spacer()
                                    Image(systemName: "arrow.right.circle.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(Color(hex: "#0C1A2E"))
                                }
                                .padding(16)
                                .background(
                                    LinearGradient(colors: [Color(hex: "#38BDF8"), Color(hex: "#7DD3FC")],
                                                   startPoint: .leading, endPoint: .trailing)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Text("— or sign in with email —")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        
                        // Email field
                        IcyTextField(placeholder: "Email", text: $email, icon: "envelope.fill", isSecure: false)
                        
                        // Password field
                        IcyTextField(placeholder: "Password", text: $password, icon: "lock.fill", isSecure: true)
                        
                        // Error
                        if !authViewModel.errorMessage.isEmpty {
                            Text(authViewModel.errorMessage)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(Color(hex: "#EF4444"))
                                .padding(.horizontal, 4)
                        }
                        
                        // Login button
                        Button(action: { authViewModel.login(email: email, password: password) }) {
                            HStack {
                                if authViewModel.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Text("Sign In")
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(colors: [Color(hex: "#38BDF8"), Color(hex: "#0EA5E9")],
                                               startPoint: .leading, endPoint: .trailing)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .disabled(authViewModel.isLoading)
                        
                        // Register link
                        Button(action: { showRegister = true }) {
                            HStack(spacing: 4) {
                                Text("Don't have an account?")
                                    .foregroundColor(.secondary)
                                Text("Sign Up")
                                    .foregroundColor(PenguColors.skyBlue)
                                    .fontWeight(.bold)
                            }
                            .font(.system(size: 14))
                        }
                    }
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 28)
                            .fill(colorScheme == .dark ? Color(hex: "#0F2744") : Color.white)
                            .shadow(color: .black.opacity(0.2), radius: 20, y: 8)
                    )
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
        }
        .sheet(isPresented: $showRegister) {
            RegisterView()
        }
    }
    
    var backgroundGradient: some View {
        LinearGradient(
            colors: [Color(hex: "#0C1A2E"), Color(hex: "#0F2744"), Color(hex: "#164E72")],
            startPoint: .top, endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

struct RegisterView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "#0C1A2E"), Color(hex: "#0F2744")], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    HStack {
                        Button(action: { presentationMode.wrappedValue.dismiss() }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    
                    PenguinView(mood: "amazing", size: 90)
                    
                    Text("Create Account")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    
                    VStack(spacing: 16) {
                        IcyTextField(placeholder: "Your Name", text: $name, icon: "person.fill", isSecure: false)
                        IcyTextField(placeholder: "Email", text: $email, icon: "envelope.fill", isSecure: false)
                        IcyTextField(placeholder: "Password (min 6 chars)", text: $password, icon: "lock.fill", isSecure: true)
                        
                        if !authViewModel.errorMessage.isEmpty {
                            Text(authViewModel.errorMessage)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(Color(hex: "#EF4444"))
                        }
                        
                        Button(action: {
                            authViewModel.register(name: name, email: email, password: password)
                            if authViewModel.isLoggedIn { presentationMode.wrappedValue.dismiss() }
                        }) {
                            HStack {
                                if authViewModel.isLoading {
                                    ProgressView().tint(.white)
                                } else {
                                    Text("Create Account")
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(LinearGradient(colors: [Color(hex: "#38BDF8"), Color(hex: "#0EA5E9")], startPoint: .leading, endPoint: .trailing))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .disabled(authViewModel.isLoading)
                    }
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 28)
                            .fill(colorScheme == .dark ? Color(hex: "#0F2744") : Color.white)
                    )
                    .padding(.horizontal, 24)
                }
            }
        }
    }
}

struct PenguDailyNotificationView: View {
    let viewModel: PenguDailyViewModel
    
    
    private var titleText: some View {
        Text("ALLOW NOTIFICATIONS ABOUT\nBONUSES AND PROMOS")
            .font(.custom("BerlinSansFBDemi-Bold", size: 24))
            .foregroundColor(.white)
            .padding(.horizontal, 12)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.ignoresSafeArea()
                
                Image(geometry.size.width > geometry.size.height ? "daily_mm_p2" : "daily_mm_p")
                    .resizable().scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .ignoresSafeArea().opacity(0.9)
                
                if geometry.size.width < geometry.size.height {
                    VStack(spacing: 12) {
                        Spacer()
                        titleText
                            .multilineTextAlignment(.center)
                        subtitleText
                            .multilineTextAlignment(.center)
                        actionButtons
                    }
                    .padding(.bottom, 24)
                } else {
                    HStack {
                        Spacer()
                        VStack(alignment: .leading, spacing: 12) {
                            Spacer()
                            titleText
                            subtitleText
                        }
                        Spacer()
                        VStack {
                            Spacer()
                            actionButtons
                        }
                        Spacer()
                    }
                    .padding(.bottom, 24)
                }
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }
    
    private var subtitleText: some View {
        Text("STAY TUNED WITH BEST OFFERS FROM\nOUR CASINO")
            .font(.custom("BerlinSansFBDemi-Bold", size: 16))
            .foregroundColor(.white.opacity(0.7))
            .padding(.horizontal, 12)
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                viewModel.requestPermission()
            } label: {
                Image("bb_pp_mm")
                    .resizable()
                    .frame(width: 300, height: 55)
            }
            
            Button {
                viewModel.deferPermission()
            } label: {
                Text("Skip")
                    .font(.custom("BerlinSansFBDemi-Bold", size: 16))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(.horizontal, 12)
    }
}

struct IcyTextField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String
    let isSecure: Bool
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(PenguColors.skyBlue)
                .frame(width: 20)
            
            if isSecure {
                SecureField(placeholder, text: $text)
                    .font(.system(size: 15))
            } else {
                TextField(placeholder, text: $text)
                    .font(.system(size: 15))
                    .autocapitalization(.none)
                    .keyboardType(icon == "envelope.fill" ? .emailAddress : .default)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(colorScheme == .dark ? Color(hex: "#1E3A5F") : Color(hex: "#F0F9FF"))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color(hex: "#38BDF8").opacity(0.3), lineWidth: 1)
                )
        )
    }
}
