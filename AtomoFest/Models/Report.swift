import Foundation

struct Report: Identifiable, Codable, Hashable {
    let id: UUID
    let reporterId: UUID?
    let postId: UUID?
    var reason: String?
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case reporterId = "reporter_id"
        case postId = "post_id"
        case reason
        case createdAt = "created_at"
    }
}

/// Payload mínimo para insertar un reporte sin tocar id/created_at.
struct ReportInsert: Encodable {
    let reporterId: UUID
    let postId: UUID
    let reason: String

    enum CodingKeys: String, CodingKey {
        case reporterId = "reporter_id"
        case postId = "post_id"
        case reason
    }
}
