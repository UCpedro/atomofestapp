import Foundation
import Supabase

struct PhotoService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    private struct PhotoInsert: Encodable {
        let user_id: UUID
        let image_url: String
        let caption: String?
    }

    private struct HiddenPatch: Encodable {
        let is_hidden: Bool
    }

    /// Trae posts visibles ordenados por created_at desc.
    func fetchPosts(limit: Int = 50) async throws -> [PhotoPost] {
        try await client
            .from("photo_posts")
            .select()
            .eq("is_hidden", value: false)
            .order("created_at", ascending: false)
            .limit(limit)
            .execute()
            .value
    }

    func fetchMyPosts(userId: UUID) async throws -> [PhotoPost] {
        try await client
            .from("photo_posts")
            .select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func countMyPosts(userId: UUID) async throws -> Int {
        let response = try await client
            .from("photo_posts")
            .select("id", head: true, count: .exact)
            .eq("user_id", value: userId)
            .execute()
        return response.count ?? 0
    }

    /// Límite de capturas por usuario (publicaciones al feed).
    static let maxPostsPerUser = 10

    /// Sube imagen al bucket `feed-photos` y crea el registro en `photo_posts`.
    @discardableResult
    func addPost(userId: UUID, jpegData: Data, caption: String?) async throws -> PhotoPost {
        let path = "\(userId.uuidString.lowercased())/\(UUID().uuidString.lowercased()).jpg"
        try await client.storage
            .from("feed-photos")
            .upload(
                path,
                data: jpegData,
                options: FileOptions(contentType: "image/jpeg", upsert: false)
            )
        let publicURL = try client.storage.from("feed-photos").getPublicURL(path: path)

        let payload = PhotoInsert(
            user_id: userId,
            image_url: publicURL.absoluteString,
            caption: caption?.isEmpty == true ? nil : caption
        )
        let created: PhotoPost = try await client
            .from("photo_posts")
            .insert(payload, returning: .representation)
            .select()
            .single()
            .execute()
            .value

        return created
    }

    /// Aumenta una reacción usando la función SQL `increment_reaction`.
    func react(postId: UUID, reaction: ReactionType) async throws {
        struct Params: Encodable {
            let post_id: UUID
            let reaction: String
        }
        try await client
            .rpc("increment_reaction", params: Params(post_id: postId, reaction: reaction.rawValue))
            .execute()
    }

    /// Crea un reporte sobre un post.
    func report(postId: UUID, reporterId: UUID, reason: String) async throws {
        let payload = ReportInsert(reporterId: reporterId, postId: postId, reason: reason)
        try await client.from("reports").insert(payload).execute()
    }

    /// Borra un post (RLS valida que sea del usuario o admin).
    func deletePost(postId: UUID) async throws {
        try await client
            .from("photo_posts")
            .delete()
            .eq("id", value: postId)
            .execute()
    }

    /// Oculta un post — admin only en la práctica (RLS lo bloquea para otros).
    func hidePost(postId: UUID) async throws {
        try await client
            .from("photo_posts")
            .update(HiddenPatch(is_hidden: true))
            .eq("id", value: postId)
            .execute()
    }

    // -------------------------------------------------------------------------
    // REALTIME — dejado preparado. Llama `subscribeToPosts(onChange:)` desde el
    // ViewModel si quieres feed en vivo. Si rompe algo, simplemente no lo uses.
    // -------------------------------------------------------------------------
    func subscribeToPosts(onChange: @escaping () -> Void) -> RealtimeChannelV2 {
        let channel = client.realtimeV2.channel("public:photo_posts")
        Task {
            let inserts = channel.postgresChange(InsertAction.self, schema: "public", table: "photo_posts")
            let updates = channel.postgresChange(UpdateAction.self, schema: "public", table: "photo_posts")
            let deletes = channel.postgresChange(DeleteAction.self, schema: "public", table: "photo_posts")
            await channel.subscribe()
            await withTaskGroup(of: Void.self) { group in
                group.addTask {
                    for await _ in inserts { await MainActor.run { onChange() } }
                }
                group.addTask {
                    for await _ in updates { await MainActor.run { onChange() } }
                }
                group.addTask {
                    for await _ in deletes { await MainActor.run { onChange() } }
                }
            }
        }
        return channel
    }
}
