import Foundation
import Supabase

struct ChallengeService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    func fetchActive() async throws -> [Challenge] {
        try await client.from("challenges").select()
            .eq("is_active", value: true)
            .order("points", ascending: true)
            .execute().value
    }

    func fetchMyCompletions(userId: UUID) async throws -> [UserChallenge] {
        try await client.from("user_challenges").select()
            .eq("user_id", value: userId)
            .execute().value
    }

    /// Marca un reto como completado y suma puntos (vía RPC `complete_challenge`).
    func complete(challengeId: UUID) async throws {
        struct Params: Encodable { let p_challenge_id: UUID }
        try await client.rpc("complete_challenge", params: Params(p_challenge_id: challengeId)).execute()
    }

    func myCompletedCount(userId: UUID) async throws -> Int {
        let response = try await client.from("user_challenges")
            .select("id", head: true, count: .exact)
            .eq("user_id", value: userId)
            .eq("is_completed", value: true)
            .execute()
        return response.count ?? 0
    }

    func globalCompletedCount() async throws -> Int {
        let response = try await client.from("user_challenges")
            .select("id", head: true, count: .exact)
            .eq("is_completed", value: true)
            .execute()
        return response.count ?? 0
    }
}
