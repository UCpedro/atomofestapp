import Foundation
import Supabase

/// Cliente Supabase compartido por toda la app.
/// La configuración vive en `SupabaseConfig.swift`.
final class SupabaseManager {
    static let shared = SupabaseManager()

    let client: SupabaseClient

    private init() {
        self.client = SupabaseClient(
            supabaseURL: SupabaseConfig.supabaseURL,
            supabaseKey: SupabaseConfig.supabaseAnonKey
        )
    }
}

/// Error envoltorio para mostrar mensajes legibles en la UI.
enum AppError: LocalizedError {
    case notConfigured
    case unauthenticated
    case snapshotLimitReached
    case message(String)

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "Supabase aún no está configurado. Edita SupabaseConfig.swift y pega tus credenciales."
        case .unauthenticated:
            return "Inicia sesión para continuar."
        case .snapshotLimitReached:
            return "Ya alcanzaste el límite de 10 instantáneas. Borra alguna para subir otra."
        case .message(let text):
            return text
        }
    }
}
