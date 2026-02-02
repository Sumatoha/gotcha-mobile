//
//  AuthViewModel.swift
//  Gotcha
//

import AuthenticationServices
import Combine
import Foundation

// MARK: - User Model

struct User: Codable, Equatable {
    let id: String
    let name: String
    let email: String?
    let googleConnected: Bool
    let appleConnected: Bool
    let createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id, name, email
        case googleConnected = "google_connected"
        case appleConnected = "apple_connected"
        case createdAt = "created_at"
    }

    init(id: String, name: String, email: String? = nil, googleConnected: Bool = false, appleConnected: Bool = false, createdAt: Date? = nil) {
        self.id = id
        self.name = name
        self.email = email
        self.googleConnected = googleConnected
        self.appleConnected = appleConnected
        self.createdAt = createdAt
    }

    init(from response: UserResponse) {
        self.id = response.id
        self.name = response.name
        self.email = response.email
        self.googleConnected = response.googleConnected
        self.appleConnected = response.appleConnected
        self.createdAt = response.createdAt
    }
}

// MARK: - Auth State

enum AuthState: Equatable {
    case unknown
    case authenticated(User)
    case unauthenticated
}

// MARK: - Auth View Model

@MainActor
final class AuthViewModel: NSObject, ObservableObject {
    // MARK: - Published Properties

    @Published var name = ""
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var isLoading = false
    @Published var showError = false
    @Published var errorMessage = ""

    // MARK: - Singleton for app-wide auth state

    static let shared = AuthViewModel()

    @Published var authState: AuthState = .unknown
    @Published var currentUser: User?

    // MARK: - Private

    private let userDefaultsKey = "currentUser"
    private let apiService = APIService.shared

    // MARK: - Init

    override init() {
        super.init()
        checkAuthState()
    }

    // MARK: - Public Methods

    func login() {
        guard validateLoginFields() else { return }

        isLoading = true

        Task {
            do {
                let response = try await apiService.login(name: name, password: password)
                let user = User(from: response.user)

                saveUser(user)
                authState = .authenticated(user)
                currentUser = user
                isLoading = false

                HapticService.success()
            } catch let error as APIError {
                isLoading = false
                showError(message: error.errorDescription ?? "Ошибка входа")
            } catch {
                isLoading = false
                showError(message: "Неверное имя или пароль")
            }
        }
    }

    func register() {
        guard validateRegisterFields() else { return }

        isLoading = true

        Task {
            do {
                let emailToSend = email.isEmpty ? nil : email
                let response = try await apiService.register(name: name, password: password, email: emailToSend)
                let user = User(from: response.user)

                saveUser(user)
                authState = .authenticated(user)
                currentUser = user
                isLoading = false

                HapticService.success()
            } catch let error as APIError {
                isLoading = false
                showError(message: error.errorDescription ?? "Ошибка регистрации")
            } catch {
                isLoading = false
                showError(message: "Не удалось зарегистрироваться")
            }
        }
    }

    func logout() {
        apiService.logout()
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
        authState = .unauthenticated
        currentUser = nil
        clearFields()
        HapticService.lightImpact()
    }

    func deleteAccount() async -> Bool {
        isLoading = true

        do {
            try await apiService.deleteAccount()
            UserDefaults.standard.removeObject(forKey: userDefaultsKey)
            authState = .unauthenticated
            currentUser = nil
            clearFields()
            isLoading = false
            HapticService.success()
            return true
        } catch let error as APIError {
            isLoading = false
            showError(message: error.errorDescription ?? "Не удалось удалить аккаунт")
            return false
        } catch {
            isLoading = false
            showError(message: "Не удалось удалить аккаунт")
            return false
        }
    }

    // MARK: - Apple Sign-In

    func completeAppleSignIn(identityToken: String, name: String?) async {
        isLoading = true

        do {
            let response = try await apiService.signInWithApple(
                identityToken: identityToken,
                name: name
            )

            let user = User(from: response.user)
            saveUser(user)
            authState = .authenticated(user)
            currentUser = user
            isLoading = false

            HapticService.success()
        } catch let error as APIError {
            isLoading = false
            showError(message: error.errorDescription ?? "Ошибка авторизации Apple")
        } catch {
            isLoading = false
            showError(message: "Не удалось войти через Apple")
        }
    }

    // MARK: - Google Sign-In

    func signInWithGoogle() {
        // Validate username first
        guard validateUsername() else { return }

        isLoading = true

        Task {
            do {
                // Get Google auth URL from backend
                let authURL = try await apiService.getGoogleAuthURL()

                guard let url = URL(string: authURL) else {
                    throw APIError.serverError("Invalid auth URL")
                }

                // Open Google OAuth in browser
                await startGoogleAuth(url: url)

            } catch let error as APIError {
                isLoading = false
                showError(message: error.errorDescription ?? "Ошибка Google авторизации")
            } catch {
                isLoading = false
                showError(message: "Не удалось войти через Google")
            }
        }
    }

    // MARK: - Google Connect (link to existing account)

    func connectGoogle() {
        isLoading = true

        Task {
            do {
                // Get Google connect URL from backend (requires auth)
                let authURL = try await apiService.getGoogleConnectURL()

                guard let url = URL(string: authURL) else {
                    throw APIError.serverError("Invalid auth URL")
                }

                // Open Google OAuth in browser for connect
                await startGoogleConnect(url: url)

            } catch let error as APIError {
                isLoading = false
                showError(message: error.errorDescription ?? "Ошибка подключения Google")
            } catch {
                isLoading = false
                showError(message: "Не удалось подключить Google")
            }
        }
    }

    @MainActor
    private func startGoogleConnect(url: URL) async {
        // Use ASWebAuthenticationSession for OAuth connect
        await withCheckedContinuation { continuation in
            let session = ASWebAuthenticationSession(
                url: url,
                callbackURLScheme: "gotcha"
            ) { [weak self] callbackURL, error in
                Task { @MainActor in
                    if let error = error {
                        self?.isLoading = false
                        let nsError = error as NSError
                        if nsError.code != ASWebAuthenticationSessionError.canceledLogin.rawValue {
                            self?.showError(message: "Подключение Google отменено")
                        }
                        continuation.resume()
                        return
                    }

                    guard let callbackURL = callbackURL else {
                        self?.isLoading = false
                        self?.showError(message: "Не удалось получить ответ от Google")
                        continuation.resume()
                        return
                    }

                    // Parse callback URL - check for connect callback
                    let components = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)
                    let queryItems = components?.queryItems ?? []

                    // Check for error
                    if let error = queryItems.first(where: { $0.name == "error" })?.value {
                        self?.isLoading = false
                        if error == "google_already_linked" {
                            self?.showError(message: "Этот Google аккаунт уже привязан к другому пользователю")
                        } else {
                            self?.showError(message: "Ошибка подключения Google")
                        }
                        continuation.resume()
                        return
                    }

                    // Check for success
                    if queryItems.first(where: { $0.name == "success" })?.value == "true" {
                        // Update current user to reflect Google connection
                        if var user = self?.currentUser {
                            user = User(
                                id: user.id,
                                name: user.name,
                                email: user.email,
                                googleConnected: true,
                                appleConnected: user.appleConnected,
                                createdAt: user.createdAt
                            )
                            self?.saveUser(user)
                            self?.currentUser = user
                            self?.authState = .authenticated(user)
                        }

                        // Update settings
                        SettingsManager.shared.googleCalendarConnected = true

                        self?.isLoading = false
                        HapticService.success()

                        // Post notification
                        NotificationCenter.default.post(name: .dataDidChange, object: nil)
                    } else {
                        self?.isLoading = false
                        self?.showError(message: "Ошибка подключения Google")
                    }

                    continuation.resume()
                }
            }

            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = false
            session.start()
        }
    }

    @MainActor
    private func startGoogleAuth(url: URL) async {
        // Use ASWebAuthenticationSession for OAuth
        await withCheckedContinuation { continuation in
            let session = ASWebAuthenticationSession(
                url: url,
                callbackURLScheme: "gotcha"
            ) { [weak self] callbackURL, error in
                Task { @MainActor in
                    if let error = error {
                        self?.isLoading = false
                        let nsError = error as NSError
                        if nsError.code != ASWebAuthenticationSessionError.canceledLogin.rawValue {
                            self?.showError(message: "Google авторизация отменена")
                        }
                        continuation.resume()
                        return
                    }

                    guard let callbackURL = callbackURL else {
                        self?.isLoading = false
                        self?.showError(message: "Не удалось получить ответ от Google")
                        continuation.resume()
                        return
                    }

                    // Parse callback URL - backend redirects with token
                    let components = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)
                    let queryItems = components?.queryItems ?? []

                    if let token = queryItems.first(where: { $0.name == "token" })?.value,
                       let userId = queryItems.first(where: { $0.name == "user_id" })?.value,
                       let userName = queryItems.first(where: { $0.name == "name" })?.value?.removingPercentEncoding {

                        // Save token and user
                        self?.apiService.authToken = token

                        let user = User(id: userId, name: userName, googleConnected: true)
                        self?.saveUser(user)
                        self?.authState = .authenticated(user)
                        self?.currentUser = user
                        self?.isLoading = false

                        HapticService.success()
                    } else {
                        self?.isLoading = false
                        self?.showError(message: "Ошибка авторизации Google")
                    }

                    continuation.resume()
                }
            }

            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = false
            session.start()
        }
    }

    func clearFields() {
        name = ""
        email = ""
        password = ""
        confirmPassword = ""
        errorMessage = ""
        showError = false
    }

    // MARK: - Private Methods

    private func checkAuthState() {
        // Check if we have a saved user and token
        if let userData = UserDefaults.standard.data(forKey: userDefaultsKey),
           let user = try? JSONDecoder().decode(User.self, from: userData),
           apiService.authToken != nil {
            authState = .authenticated(user)
            currentUser = user
        } else {
            authState = .unauthenticated
        }
    }

    private func saveUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }

    private func validateUsername() -> Bool {
        if name.isEmpty {
            showError(message: "Введите имя пользователя")
            return false
        }

        if name.count < 2 {
            showError(message: "Имя пользователя должно быть не менее 2 символов")
            return false
        }

        // Only allow letters, numbers, and hyphens
        let allowedCharacters = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-"))
        if name.unicodeScalars.contains(where: { !allowedCharacters.contains($0) }) {
            showError(message: "Только латиница, цифры и дефис")
            return false
        }

        return true
    }

    private func validateLoginFields() -> Bool {
        guard validateUsername() else { return false }

        if password.isEmpty {
            showError(message: "Введите пароль")
            return false
        }

        if password.count < 4 {
            showError(message: "Пароль должен быть не менее 4 символов")
            return false
        }

        return true
    }

    private func validateRegisterFields() -> Bool {
        if !validateLoginFields() {
            return false
        }

        if password != confirmPassword {
            showError(message: "Пароли не совпадают")
            return false
        }

        return true
    }

    private func showError(message: String) {
        errorMessage = message
        showError = true
        HapticService.error()
    }
}

// MARK: - ASWebAuthenticationPresentationContextProviding

extension AuthViewModel: ASWebAuthenticationPresentationContextProviding {
    nonisolated func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        return ASPresentationAnchor()
    }
}
