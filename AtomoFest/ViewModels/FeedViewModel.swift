import Foundation
import UIKit

@MainActor
final class FeedViewModel: ObservableObject {
    @Published var posts: [PhotoPost] = []
    @Published var isLoading = false
    @Published var isUploading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    private let photos = PhotoService()
    private let moderation = ModerationService()

    func load(currentUserId: UUID?) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            let raw = try await photos.fetchPosts()
            if let currentUserId {
                let blocked = (try? await moderation.blockedUserIds(for: currentUserId)) ?? []
                posts = raw.filter { post in
                    guard let userId = post.userId else { return true }
                    return !blocked.contains(userId)
                }
            } else {
                posts = raw
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func addPost(image: UIImage, caption: String, userId: UUID) async {
        guard let data = image.jpegData(compressionQuality: 0.75) else {
            errorMessage = "No se pudo procesar la imagen."
            return
        }
        isUploading = true
        errorMessage = nil
        do {
            let post = try await photos.addPost(userId: userId, jpegData: data, caption: caption)
            posts.insert(post, at: 0)
            successMessage = "¡Foto publicada!"
        } catch {
            errorMessage = error.localizedDescription
        }
        isUploading = false
    }

    func react(to post: PhotoPost, with reaction: ReactionType) async {
        // Update optimista.
        if let idx = posts.firstIndex(where: { $0.id == post.id }) {
            switch reaction {
            case .fire:  posts[idx].reactionFire  += 1
            case .heart: posts[idx].reactionHeart += 1
            case .laugh: posts[idx].reactionLaugh += 1
            case .atom:  posts[idx].reactionAtom  += 1
            }
        }
        do {
            try await photos.react(postId: post.id, reaction: reaction)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func report(post: PhotoPost, reason: String, reporterId: UUID) async {
        do {
            try await photos.report(postId: post.id, reporterId: reporterId, reason: reason)
            successMessage = "Reporte enviado. Gracias por mantener la comunidad segura."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteOwnPost(_ post: PhotoPost) async {
        do {
            try await photos.deletePost(postId: post.id)
            posts.removeAll { $0.id == post.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func hidePost(_ post: PhotoPost) async {
        do {
            try await photos.hidePost(postId: post.id)
            posts.removeAll { $0.id == post.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
