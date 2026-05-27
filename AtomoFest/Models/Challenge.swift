import Foundation

struct Challenge: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var description: String?
    var points: Int
    var challengeType: String
    var isActive: Bool

    enum CodingKeys: String, CodingKey {
        case id, title, description, points
        case challengeType = "challenge_type"
        case isActive = "is_active"
    }
}
