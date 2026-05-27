import Foundation
import Supabase

/// Servicio "cajón": zonas, agenda (foto grupal), ruleta — todo lo que no
/// merece su propio archivo.
struct EventExperienceService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    // MARK: - Zonas

    func fetchZones() async throws -> [EventZone] {
        try await client.from("event_zones").select()
            .order("name", ascending: true)
            .execute().value
    }

    // MARK: - Schedule / foto grupal

    func fetchGroupPhotoSchedule() async throws -> EventScheduleItem? {
        let rows: [EventScheduleItem] = try await client.from("event_schedule").select()
            .eq("key", value: "group_photo")
            .limit(1)
            .execute().value
        return rows.first
    }

    func upsertGroupPhotoSchedule(scheduledAt: Date, featuredPostId: UUID?) async throws {
        struct Upsert: Encodable {
            let key: String
            let title: String
            let scheduled_at: Date
            let featured_post_id: UUID?
        }
        try await client.from("event_schedule")
            .upsert(
                Upsert(key: "group_photo", title: "Foto grupal", scheduled_at: scheduledAt, featured_post_id: featuredPostId),
                onConflict: "key"
            )
            .execute()
    }

    // MARK: - Ruleta

    func mySpin(userId: UUID) async throws -> RouletteSpin? {
        let rows: [RouletteSpin] = try await client.from("roulette_spins").select()
            .eq("user_id", value: userId)
            .limit(1)
            .execute().value
        return rows.first
    }

    func spin() async throws -> RouletteResult {
        let rows: [RouletteResult] = try await client.rpc("spin_roulette").execute().value
        guard let first = rows.first else {
            throw AppError.message("La ruleta no devolvió un resultado.")
        }
        return first
    }
}
