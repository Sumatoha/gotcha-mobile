//
//  AuthView.swift
//  Gotcha
//

import AuthenticationServices
import SwiftUI

// MARK: - Auth View

struct AuthView: View {
    @ObservedObject private var viewModel = AuthViewModel.shared
    @State private var showPasswordLogin = false
    @State private var isRegistering = false

    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Logo & Title
                    headerSection
                        .padding(.top, 100)

                    // Name field (optional, only for OAuth)
                    if !showPasswordLogin {
                        nameSection
                            .padding(.top, 48)
                    }

                    // Sign In Button
                    signInButton
                        .padding(.top, 32)

                    Spacer(minLength: 50)
                }
                .padding(.horizontal, 24)
            }
        }
        .alert("Ошибка", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage)
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(spacing: 16) {
            // Logo
            ZStack {
                Circle()
                    .stroke(Color.appAccent, lineWidth: 2)
                    .frame(width: 80, height: 80)

                Image(systemName: "waveform")
                    .font(.system(size: 32, weight: .light))
                    .foregroundColor(.appAccent)
            }

            // Title
            Text("GOTCHA")
                .font(.system(size: 28, weight: .bold))
                .tracking(4)
                .foregroundColor(.textPrimary)

            // Subtitle
            Text("Голосовой помощник")
                .font(AppTypography.body())
                .foregroundColor(.textSecondary)
        }
    }

    // MARK: - Name Section

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Имя пользователя")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.textSecondary)

            AuthTextField(
                icon: "person",
                placeholder: "Например: ivan123",
                text: $viewModel.name,
                autocapitalization: .never
            )

            Text("Латиница, цифры и дефис")
                .font(.system(size: 12))
                .foregroundColor(.textSecondary.opacity(0.7))
        }
    }

    // MARK: - Sign In Buttons

    private var signInButton: some View {
        VStack(spacing: 12) {
            // Sign in with Google (primary)
            Button {
                HapticService.mediumImpact()
                viewModel.signInWithGoogle()
            } label: {
                HStack(spacing: 12) {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .black))
                        Text("Вход...")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.black)
                    } else {
                        Image(systemName: "g.circle.fill")
                            .font(.system(size: 20, weight: .medium))

                        Text("Войти через Google")
                            .font(.system(size: 17, weight: .semibold))
                    }
                }
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.white)
                .cornerRadius(16)
            }
            .disabled(viewModel.isLoading)

            // Divider
            HStack {
                Rectangle()
                    .fill(Color.cardBorder)
                    .frame(height: 1)
                Text("или")
                    .font(.system(size: 14))
                    .foregroundColor(.textSecondary)
                Rectangle()
                    .fill(Color.cardBorder)
                    .frame(height: 1)
            }
            .padding(.vertical, 8)

            // Sign in with Apple
            SignInWithAppleButton(.signIn) { request in
                request.requestedScopes = [.fullName, .email]
            } onCompletion: { result in
                switch result {
                case .success(let authorization):
                    handleAppleSignIn(authorization)
                case .failure(let error):
                    let nsError = error as NSError
                    // Don't show error for user cancellation
                    if nsError.code != ASAuthorizationError.canceled.rawValue {
                        viewModel.errorMessage = "Ошибка авторизации Apple"
                        viewModel.showError = true
                        print("[Apple Auth] Error: \(error)")
                    }
                }
            }
            .signInWithAppleButtonStyle(.white)
            .frame(height: 56)
            .cornerRadius(16)

            // Password login toggle
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    showPasswordLogin.toggle()
                    if !showPasswordLogin {
                        isRegistering = false
                    }
                }
                HapticService.lightImpact()
            } label: {
                HStack(spacing: 6) {
                    Text(showPasswordLogin ? "Скрыть" : "Войти по паролю")
                        .font(.system(size: 14, weight: .medium))
                    Image(systemName: showPasswordLogin ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(.textSecondary)
            }
            .padding(.top, 16)

            // Password login section
            if showPasswordLogin {
                passwordLoginSection
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

        }
    }

    // MARK: - Password Login Section

    private var passwordLoginSection: some View {
        VStack(spacing: 16) {
            // Username field
            VStack(alignment: .leading, spacing: 4) {
                AuthTextField(
                    icon: "person",
                    placeholder: "Например: ivan123",
                    text: $viewModel.name,
                    autocapitalization: .never
                )
                Text("Латиница, цифры и дефис")
                    .font(.system(size: 12))
                    .foregroundColor(.textSecondary.opacity(0.7))
                    .padding(.leading, 4)
            }

            // Email field (only for registration)
            if isRegistering {
                AuthTextField(
                    icon: "envelope",
                    placeholder: "Email (опционально)",
                    text: $viewModel.email,
                    keyboardType: .emailAddress,
                    autocapitalization: .never
                )
            }

            // Password field
            AuthTextField(
                icon: "lock",
                placeholder: "Пароль",
                text: $viewModel.password,
                isSecure: true
            )

            // Confirm password (only for registration)
            if isRegistering {
                AuthTextField(
                    icon: "lock",
                    placeholder: "Подтвердите пароль",
                    text: $viewModel.confirmPassword,
                    isSecure: true
                )
            }

            // Login/Register button
            Button {
                HapticService.mediumImpact()
                if isRegistering {
                    viewModel.register()
                } else {
                    viewModel.login()
                }
            } label: {
                HStack(spacing: 8) {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    }
                    Text(isRegistering ? "Зарегистрироваться" : "Войти")
                        .font(.system(size: 17, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.appAccent)
                .cornerRadius(16)
            }
            .disabled(viewModel.isLoading)

            // Toggle register/login
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isRegistering.toggle()
                    viewModel.confirmPassword = ""
                }
                HapticService.lightImpact()
            } label: {
                Text(isRegistering ? "Уже есть аккаунт? Войти" : "Нет аккаунта? Создать")
                    .font(.system(size: 14))
                    .foregroundColor(.appAccent)
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Apple Sign In Handler

    private func handleAppleSignIn(_ authorization: ASAuthorization) {
        // Validate username first
        if viewModel.name.isEmpty {
            viewModel.errorMessage = "Сначала введите имя пользователя"
            viewModel.showError = true
            HapticService.error()
            return
        }

        // Validate username format
        let allowedCharacters = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-"))
        if viewModel.name.unicodeScalars.contains(where: { !allowedCharacters.contains($0) }) {
            viewModel.errorMessage = "Латиница, цифры и дефис"
            viewModel.showError = true
            HapticService.error()
            return
        }

        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let identityTokenData = appleIDCredential.identityToken,
              let identityToken = String(data: identityTokenData, encoding: .utf8) else {
            return
        }

        Task {
            await viewModel.completeAppleSignIn(identityToken: identityToken, name: viewModel.name)
        }
    }
}

// MARK: - Auth Text Field

struct AuthTextField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences
    var isSecure: Bool = false

    @State private var isSecureTextVisible = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.textSecondary)
                .frame(width: 24)

            if isSecure && !isSecureTextVisible {
                SecureField(placeholder, text: $text)
                    .font(AppTypography.body())
                    .foregroundColor(.textPrimary)
                    .tint(.appAccent)
            } else {
                TextField(placeholder, text: $text)
                    .font(AppTypography.body())
                    .foregroundColor(.textPrimary)
                    .keyboardType(keyboardType)
                    .textInputAutocapitalization(autocapitalization)
                    .tint(.appAccent)
            }

            if isSecure {
                Button {
                    isSecureTextVisible.toggle()
                } label: {
                    Image(systemName: isSecureTextVisible ? "eye.slash" : "eye")
                        .font(.system(size: 16))
                        .foregroundColor(.textSecondary)
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.cardBorder, lineWidth: 1)
        )
    }
}

// MARK: - Preview

#Preview {
    AuthView()
}
