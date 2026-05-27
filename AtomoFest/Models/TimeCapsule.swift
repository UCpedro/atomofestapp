import Foundation

struct TimeCapsule: Identifiable, Codable, Hashable {
    let id: UUID
    let userId: UUID?
    var message: String?
    var imageURL: String?
    var unlockAt: Date
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id, message
        case userId = "user_id"
        case imageURL = "image_url"
        case unlockAt = "unlock_at"
        case createdAt = "created_at"
    }

    var isUnlocked: Bool { unlockAt <= Date() }
}
