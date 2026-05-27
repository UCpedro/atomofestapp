import Foundation
import Supabase
import UIKit

struct TimeCapsuleService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    /// Cápsulas visibles (la propia siempre + las ya desbloqueadas).
    func fetchVisible() async throws -> [TimeCapsule] {
        try await client.from("time_capsules").select()
            .order("created_at", ascending: false)
            .execute().value
    }

    func fetchMine(userId: UUID) async throws -> [TimeCapsule] {
        try await client.from("time_capsules").select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: false)
            .execute().value
    }

    @discardableResult
    func add(userId: UUID, message: String?, image: UIImage?, unlockAt: Date) async throws -> TimeCapsule {
        var imageURL: String?
        if let image, let data = image.jpegData(compressionQuality: 0.8) {
            let path = "\(userId.uuidString.lowercased())/\(UUID().uuidString.lowercased()).jpg"
            try await client.storage.from("time-capsules").upload(
                path, data: data,
                options: FileOptions(contentType: "image/jpeg", upsert: false)
            )
            imageURL = try client.storage.from("time-capsules").getPublicURL(path: path).absoluteString
        }
        struct Insert: Encodable {
            let user_id: UUID
            let message: String?
            let image_url: String?
            let unlock_at: Date
        }
        return try await client.from("time_capsules")
            .insert(Insert(user_id: userId, message: message, image_url: imageURL, unlock_at: unlockAt), returning: .representation)
            .select().single().execute().value
    }

    func delete(_ capsule: TimeCapsule) async throws {
        try await client.from("time_capsules").delete()
            .eq("id", value: capsule.id)
            .execute()
    }

    /// Por defecto, una cápsula se abre al día siguiente a las 12:00.
    static func defaultUnlockDate(from now: Date = Date()) -> Date {
        var cal = Calendar.current
        cal.timeZone = TimeZone.current
        let tomorrow = cal.date(byAdding: .day, value: 1, to: now) ?? now
        return cal.date(bySettingHour: 12, minute: 0, second: 0, of: tomorrow) ?? tomorrow
    }
}
