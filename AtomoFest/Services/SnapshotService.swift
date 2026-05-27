import Foundation
import Supabase

struct SnapshotService {
    static let maxPerUser = 10

    private var client: SupabaseClient { SupabaseManager.shared.client }

    private struct SnapshotInsert: Encodable {
        let user_id: UUID
        let image_url: String
        let caption: String?
        let expires_at: Date?
    }

    func fetchMySnapshots(userId: UUID) async throws -> [Snapshot] {
        try await client
            .from("snapshots")
            .select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func countMySnapshots(userId: UUID) async throws -> Int {
        let response = try await client
            .from("snapshots")
            .select("id", head: true, count: .exact)
            .eq("user_id", value: userId)
            .execute()
        return response.count ?? 0
    }

    @discardableResult
    func addSnapshot(userId: UUID, jpegData: Data, caption: String?) async throws -> Snapshot {
        let current = try await countMySnapshots(userId: userId)
        guard current < Self.maxPerUser else {
            throw AppError.snapshotLimitReached
        }

        let path = "\(userId.uuidString.lowercased())/\(UUID().uuidString.lowercased()).jpg"
        try await client.storage
            .from("snapshots")
            .upload(
                path,
                data: jpegData,
                options: FileOptions(contentType: "image/jpeg", upsert: false)
            )
        let publicURL = try client.storage.from("snapshots").getPublicURL(path: path)

        let payload = SnapshotInsert(
            user_id: userId,
            image_url: publicURL.absoluteString,
            caption: caption?.isEmpty == true ? nil : caption,
            expires_at: Date().addingTimeInterval(60 * 60 * 24)
        )
        let created: Snapshot = try await client
            .from("snapshots")
            .insert(payload, returning: .representation)
            .select()
            .single()
            .execute()
            .value
        return created
    }

    func deleteSnapshot(_ snapshot: Snapshot) async throws {
        try await client
            .from("snapshots")
            .delete()
            .eq("id", value: snapshot.id)
            .execute()

        // Best-effort: borrar también el archivo de Storage.
        if let path = storagePath(from: snapshot.imageURL, bucket: "snapshots") {
            _ = try? await client.storage.from("snapshots").remove(paths: [path])
        }
    }

    /// Extrae el path relativo dentro del bucket a partir de la URL pública.
    private func storagePath(from urlString: String, bucket: String) -> String? {
        guard let url = URL(string: urlString) else { return nil }
        let marker = "/storage/v1/object/public/\(bucket)/"
        guard let range = url.absoluteString.range(of: marker) else { return nil }
        return String(url.absoluteString[range.upperBound...])
    }
}
