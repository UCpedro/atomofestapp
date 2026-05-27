import Foundation

struct EventAnnouncement: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var message: String
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case message
        case createdAt = "created_at"
    }
}

struct EventInfo: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String?
    var date: String?
    var time: String?
    var location: String?
    var dressCode: String?
    var description: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case date
        case time
        case location
        case dressCode = "dress_code"
        case description
    }
}
