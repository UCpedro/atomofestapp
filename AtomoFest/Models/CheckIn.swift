import Foundation

struct CheckIn: Identifiable, Codable, Hashable {
    let id: UUID
    let userId: UUID?
    var checkedInAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case checkedInAt = "checked_in_at"
    }
}
