import Foundation
import Supabase

struct AuthService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    /// Sesión actual, si existe.
    func currentSession() async -> Session? {
        try? await client.auth.session
    }

    /// User ID actual o nil si no hay sesión.
    func currentUserId() async -> UUID? {
        guard let session = try? await client.auth.session else { return nil }
        return session.user.id
    }

    func signIn(email: String, password: String) async throws -> Session {
        try await client.auth.signIn(email: email, password: password)
    }

    /// Crea cuenta. Si la confirmación por email está activa en Supabase, la
    /// `session` puede ser nil hasta que el usuario confirme.
    @discardableResult
    func signUp(email: String, password: String, displayName: String?) async throws -> AuthResponse {
        let metadata: [String: AnyJSON] = [
            "display_name": .string(displayName ?? "")
        ]
        return try await client.auth.signUp(
            email: email,
            password: password,
            data: metadata
        )
    }

    func signOut() async throws {
        try await client.auth.signOut()
    }

    /// Stream de cambios de estado de auth — útil para mantener el AuthGate sincronizado.
    func authStateChanges() -> AsyncStream<(event: AuthChangeEvent, session: Session?)> {
        client.auth.authStateChanges
    }
}
