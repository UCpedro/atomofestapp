import Foundation
import Supabase

struct BingoService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    func fetchTiles() async throws -> [BingoTile] {
        try await client.from("bingo_tiles").select()
            .order("position", ascending: true)
            .execute().value
    }

    func fetchMyProgress(userId: UUID) async throws -> [UserBingoTile] {
        try await client.from("user_bingo_tiles").select()
            .eq("user_id", value: userId)
            .execute().value
    }

    /// Toggle de una casilla con upsert.
    func toggle(tileId: UUID, userId: UUID, isChecked: Bool) async throws {
        struct Upsert: Encodable {
            let user_id: UUID
            let tile_id: UUID
            let is_checked: Bool
            let checked_at: Date?
        }
        try await client.from("user_bingo_tiles")
            .upsert(
                Upsert(user_id: userId, tile_id: tileId, is_checked: isChecked, checked_at: isChecked ? Date() : nil),
                onConflict: "user_id,tile_id"
            )
            .execute()
    }
}
