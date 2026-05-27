import Foundation
import Supabase

struct FeatureFlagsService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    /// Lee el valor de un flag. Devuelve false si no existe o falla la consulta
    /// (fallback seguro: la app queda en modo lite).
    func fetchFlag(key: String) async -> Bool {
        struct Row: Decodable { let enabled: Bool }
        do {
            let rows: [Row] = try await client.from("feature_flags")
                .select("enabled")
                .eq("key", value: key)
                .limit(1)
                .execute().value
            return rows.first?.enabled ?? false
        } catch {
            return false
        }
    }
}

/// Estado global de flags. Se inyecta vía @EnvironmentObject.
@MainActor
final class AppFeatures: ObservableObject {
    /// true → muestra tab "Fiesta" y cards de experiencia.
    /// false → modo lite (App Store review).
    @Published var partyEnabled: Bool = false
    @Published var isLoaded: Bool = false

    private let service = FeatureFlagsService()

    func load() async {
        partyEnabled = await service.fetchFlag(key: "party_features")
        isLoaded = true
    }

    func reload() async { await load() }
}
