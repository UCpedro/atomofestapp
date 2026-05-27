import Foundation
import Supabase

struct CheckInService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    func myCheckIn(userId: UUID) async throws -> CheckIn? {
        let rows: [CheckIn] = try await client.from("check_ins").select()
            .eq("user_id", value: userId)
            .limit(1)
            .execute().value
        return rows.first
    }

    @discardableResult
    func checkIn(userId: UUID) async throws -> CheckIn {
        struct Insert: Encodable { let user_id: UUID }
        return try await client.from("check_ins")
            .insert(Insert(user_id: userId), returning: .representation)
            .select().single().execute().value
    }

    func totalCheckIns() async throws -> Int {
        let response = try await client.from("check_ins").select("id", head: true, count: .exact).execute()
        return response.count ?? 0
    }
}
