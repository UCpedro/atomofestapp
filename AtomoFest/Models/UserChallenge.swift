import Foundation

struct UserChallenge: Identifiable, Codable, Hashable {
    let id: UUID
    let userId: UUID?
    let challengeId: UUID?
    var isCompleted: Bool
    var completedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case challengeId = "challenge_id"
        case isCompleted = "is_completed"
        case completedAt = "completed_at"
    }
}
