import Foundation
import Supabase

@MainActor
final class AuthViewModel: ObservableObject {
    enum State: Equatable {
        case loading
        case signedOut
        case signedIn(userId: UUID)
    }

    @Published var state: State = .loading
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let auth = AuthService()
    private var stateTask: Task<Void, Never>?

    init() {
        Task { await bootstrap() }
    }

    deinit { stateTask?.cancel() }

    func bootstrap() async {
        guard SupabaseConfig.isConfigured else {
            state = .signedOut
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        if let userId = await auth.currentUserId() {
            state = .signedIn(userId: userId)
        } else {
            state = .signedOut
        }
        // Escucha cambios de sesión en segundo plano.
        stateTask?.cancel()
        stateTask = Task { [weak self] in
            guard let self else { return }
            for await (event, session) in self.auth.authStateChanges() {
                await MainActor.run {
                    switch event {
                    case .signedIn, .tokenRefreshed, .userUpdated, .initialSession:
                        if let userId = session?.user.id {
                            self.state = .signedIn(userId: userId)
                        } else {
                            self.state = .signedOut
                        }
                    case .signedOut:
                        self.state = .signedOut
                    default:
                        break
                    }
                }
            }
        }
    }

    func signIn(email: String, password: String) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            let session = try await auth.signIn(email: email, password: password)
            state = .signedIn(userId: session.user.id)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func signUp(email: String, password: String, displayName: String?) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            let response = try await auth.signUp(email: email, password: password, displayName: displayName)
            if let userId = response.session?.user.id {
                state = .signedIn(userId: userId)
            } else {
                // Confirmación por email pendiente.
                errorMessage = "Revisa tu correo para confirmar la cuenta."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func signOut() async {
        do {
            try await auth.signOut()
            state = .signedOut
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
