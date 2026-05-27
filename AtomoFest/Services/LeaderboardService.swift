import Foundation
import Supabase

enum LeaderboardKind {
    case photos, reactions, challenges, viral
}

struct LeaderboardService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    func fetch(kind: LeaderboardKind, limit: Int = 20) async throws -> [LeaderboardEntry] {
        let viewName: String
        let orderBy: String
        switch kind {
        case .photos:     viewName = "leaderboard_photos";     orderBy = "total_photos"
        case .reactions:  viewName = "leaderboard_reactions";  orderBy = "total_reactions_received"
        case .challenges: viewName = "leaderboard_challenges"; orderBy = "completed_challenges"
        case .viral:      viewName = "leaderboard_viral_posts"; orderBy = "total_reactions"
        }
        return try await client.from(viewName).select()
            .order(orderBy, ascending: false)
            .limit(limit)
            .execute().value
    }

    func fetchViral(limit: Int = 20) async throws -> [ViralPostEntry] {
        try await client.from("leaderboard_viral_posts").select()
            .order("total_reactions", ascending: false)
            .limit(limit)
            .execute().value
    }
}
