import Foundation
import UIKit

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var profile: AppUser?
    @Published var myPosts: [PhotoPost] = []
    @Published var mySnapshots: [Snapshot] = []
    @Published var medals: [Medal] = Medal.mockCatalog
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    private let profileService = ProfileService()
    private let photoService = PhotoService()
    private let snapshotService = SnapshotService()
    private let moderation = ModerationService()

    func load(userId: UUID) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            profile = try await profileService.fetchOrCreateMyProfile()
            async let posts = photoService.fetchMyPosts(userId: userId)
            async let snaps = snapshotService.fetchMySnapshots(userId: userId)
            myPosts = (try? await posts) ?? []
            mySnapshots = (try? await snaps) ?? []
            refreshMedals()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func updateUsername(_ username: String, displayName: String?) async {
        guard let userId = profile?.id else { return }
        do {
            try await profileService.updateUsername(userId: userId, username: username, displayName: displayName)
            profile?.username = username
            profile?.displayName = displayName
            successMessage = "Perfil actualizado."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func uploadAvatar(image: UIImage) async {
        guard let userId = profile?.id,
              let data = image.jpegData(compressionQuality: 0.8) else { return }
        do {
            let url = try await profileService.uploadAvatar(userId: userId, jpegData: data)
            profile?.avatarURL = url
            successMessage = "Avatar actualizado."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func blockUser(_ blockedId: UUID) async {
        guard let userId = profile?.id else { return }
        do {
            try await moderation.blockUser(blockerId: userId, blockedId: blockedId)
            successMessage = "Usuario bloqueado."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func refreshMedals() {
        var updated = Medal.mockCatalog
        if !myPosts.isEmpty,
           let idx = updated.firstIndex(where: { $0.id == "first_post" }) {
            updated[idx].unlocked = true
        }
        if mySnapshots.count >= 10,
           let idx = updated.firstIndex(where: { $0.id == "ten_snapshots" }) {
            updated[idx].unlocked = true
        }
        let totalReactions = myPosts.map { $0.reactionFire + $0.reactionHeart + $0.reactionLaugh + $0.reactionAtom }.max() ?? 0
        if totalReactions >= 10,
           let idx = updated.firstIndex(where: { $0.id == "popular_post" }) {
            updated[idx].unlocked = true
        }
        medals = updated
    }
}
