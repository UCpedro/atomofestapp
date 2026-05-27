import Foundation
import Supabase

/// Calcula el termómetro de energía global haciendo conteos HEAD en paralelo.
struct EnergyService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    func fetchSummary() async throws -> EnergySummary {
        async let photos       = countTable("photo_posts")
        async let votes        = countTable("poll_votes")
        async let songRequests = countTable("song_requests")
        async let challenges   = countTable("user_challenges", equals: ("is_completed", true))
        async let reactions    = sumReactions()
        return EnergySummary(
            totalPhotos:              (try? await photos)       ?? 0,
            totalReactions:           (try? await reactions)    ?? 0,
            totalVotes:               (try? await votes)        ?? 0,
            totalSongRequests:        (try? await songRequests) ?? 0,
            totalCompletedChallenges: (try? await challenges)   ?? 0
        )
    }

    private func countTable(_ table: String, equals filter: (String, Bool)? = nil) async throws -> Int {
        var query = client.from(table).select("id", head: true, count: .exact)
        if let filter { query = query.eq(filter.0, value: filter.1) }
        let response = try await query.execute()
        return response.count ?? 0
    }

    /// Suma rápida de reacciones: trae todas las filas y suma client-side.
    /// Para eventos pequeños esto es suficiente; con escala mayor conviene una vista SQL.
    private func sumReactions() async throws -> Int {
        struct Row: Decodable {
            let reaction_fire: Int
            let reaction_heart: Int
            let reaction_laugh: Int
            let reaction_atom: Int
        }
        let rows: [Row] = try await client.from("photo_posts")
            .select("reaction_fire,reaction_heart,reaction_laugh,reaction_atom")
            .execute().value
        return rows.reduce(0) { $0 + $1.reaction_fire + $1.reaction_heart + $1.reaction_laugh + $1.reaction_atom }
    }
}
