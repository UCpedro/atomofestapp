import Foundation
import Supabase

struct ModerationService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    private struct BlockInsert: Encodable {
        let blocker_id: UUID
        let blocked_id: UUID
    }

    /// Bloquea a otro usuario. Idempotente gracias al UNIQUE(blocker, blocked).
    func blockUser(blockerId: UUID, blockedId: UUID) async throws {
        try await client
            .from("blocked_users")
            .upsert(
                BlockInsert(blocker_id: blockerId, blocked_id: blockedId),
                onConflict: "blocker_id,blocked_id"
            )
            .execute()
    }

    func unblockUser(blockerId: UUID, blockedId: UUID) async throws {
        try await client
            .from("blocked_users")
            .delete()
            .eq("blocker_id", value: blockerId)
            .eq("blocked_id", value: blockedId)
            .execute()
    }

    func blockedUserIds(for blockerId: UUID) async throws -> [UUID] {
        struct Row: Decodable { let blocked_id: UUID }
        let rows: [Row] = try await client
            .from("blocked_users")
            .select("blocked_id")
            .eq("blocker_id", value: blockerId)
            .execute()
            .value
        return rows.map(\.blocked_id)
    }

    func fetchAnnouncements() async throws -> [EventAnnouncement] {
        try await client
            .from("event_announcements")
            .select()
            .order("created_at", ascending: false)
            .limit(20)
            .execute()
            .value
    }

    func fetchEventInfo() async throws -> EventInfo? {
        let result: [EventInfo] = try await client
            .from("event_info")
            .select()
            .limit(1)
            .execute()
            .value
        return result.first
    }
}
