import Foundation
import Supabase

struct ProfileService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    /// Carga el perfil del usuario actual. Si no existe (puede pasar en
    /// proyectos donde no se haya creado el trigger SQL), lo crea.
    func fetchOrCreateMyProfile() async throws -> AppUser {
        guard let userId = try? await client.auth.session.user.id else {
            throw AppError.unauthenticated
        }

        let existing: AppUser? = try? await client
            .from("profiles")
            .select()
            .eq("id", value: userId)
            .limit(1)
            .single()
            .execute()
            .value

        if let existing { return existing }

        // Fallback: crear perfil mínimo.
        let newProfile = AppUser(
            id: userId,
            username: "atomo_\(userId.uuidString.prefix(8).lowercased())",
            displayName: "Átomo Anónimo",
            avatarURL: nil,
            atomPoints: 0,
            isAdmin: false,
            createdAt: nil
        )
        try await client.from("profiles").insert(newProfile).execute()
        return newProfile
    }

    func fetchProfile(userId: UUID) async throws -> AppUser {
        try await client
            .from("profiles")
            .select()
            .eq("id", value: userId)
            .limit(1)
            .single()
            .execute()
            .value
    }

    func updateUsername(userId: UUID, username: String, displayName: String?) async throws {
        struct Patch: Encodable {
            let username: String
            let display_name: String?
        }
        try await client
            .from("profiles")
            .update(Patch(username: username, display_name: displayName))
            .eq("id", value: userId)
            .execute()
    }

    func uploadAvatar(userId: UUID, jpegData: Data) async throws -> String {
        let path = "\(userId.uuidString.lowercased())/avatar-\(Int(Date().timeIntervalSince1970)).jpg"
        try await client.storage
            .from("avatars")
            .upload(
                path,
                data: jpegData,
                options: FileOptions(contentType: "image/jpeg", upsert: true)
            )
        let publicURL = try client.storage.from("avatars").getPublicURL(path: path)

        struct AvatarPatch: Encodable { let avatar_url: String }
        try await client
            .from("profiles")
            .update(AvatarPatch(avatar_url: publicURL.absoluteString))
            .eq("id", value: userId)
            .execute()

        return publicURL.absoluteString
    }
}
