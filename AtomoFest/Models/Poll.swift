import Foundation

struct Poll: Identifiable, Codable, Hashable {
    let id: UUID
    var question: String
    var category: String?
    var isActive: Bool
    var createdBy: UUID?
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id, question, category
        case isActive = "is_active"
        case createdBy = "created_by"
        case createdAt = "created_at"
    }
}
