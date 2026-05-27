import Foundation

struct LeaderboardEntry: Identifiable, Codable, Hashable {
    let userId: UUID?
    var displayName: String?
    var avatarURL: String?
    var totalPhotos: Int?
    var completedChallenges: Int?
    var totalReactionsReceived: Int?

    var id: UUID { userId ?? UUID() }

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case displayName = "display_name"
        case avatarURL = "avatar_url"
        case totalPhotos = "total_photos"
        case completedChallenges = "completed_challenges"
        case totalReactionsReceived = "total_reactions_received"
    }

    var primaryScore: Int {
        totalPhotos ?? completedChallenges ?? totalReactionsReceived ?? 0
    }
}

struct ViralPostEntry: Identifiable, Codable, Hashable {
    let postId: UUID
    var userId: UUID?
    var imageURL: String
    var displayName: String?
    var totalReactions: Int

    var id: UUID { postId }

    enum CodingKeys: String, CodingKey {
        case postId = "post_id"
        case userId = "user_id"
        case imageURL = "image_url"
        case displayName = "display_name"
        case totalReactions = "total_reactions"
    }
}
