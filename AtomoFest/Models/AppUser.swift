import Foundation

struct AppUser: Identifiable, Codable, Hashable {
    let id: UUID
    var username: String?
    var displayName: String?
    var avatarURL: String?
    var atomPoints: Int
    var isAdmin: Bool
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case username
        case displayName = "display_name"
        case avatarURL = "avatar_url"
        case atomPoints = "atom_points"
        case isAdmin = "is_admin"
        case createdAt = "created_at"
    }
}

extension AppUser {
    static let placeholder = AppUser(
        id: UUID(),
        username: "atomo_demo",
        displayName: "Átomo Demo",
        avatarURL: nil,
        atomPoints: 0,
        isAdmin: false,
        createdAt: Date()
    )
}
