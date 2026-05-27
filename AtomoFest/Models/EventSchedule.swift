import Foundation

struct EventScheduleItem: Identifiable, Codable, Hashable {
    let id: UUID
    var key: String
    var title: String
    var scheduledAt: Date?
    var featuredPostId: UUID?

    enum CodingKeys: String, CodingKey {
        case id, key, title
        case scheduledAt = "scheduled_at"
        case featuredPostId = "featured_post_id"
    }
}

struct EventZone: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var description: String?
    var positionX: Double?
    var positionY: Double?
    var icon: String?

    enum CodingKeys: String, CodingKey {
        case id, name, description, icon
        case positionX = "position_x"
        case positionY = "position_y"
    }
}

struct RouletteSpin: Identifiable, Codable, Hashable {
    let id: UUID
    let userId: UUID?
    var result: String
    var pointsAwarded: Int
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id, result
        case userId = "user_id"
        case pointsAwarded = "points_awarded"
        case createdAt = "created_at"
    }
}

struct RouletteResult: Codable, Hashable {
    let result: String
    let pointsAwarded: Int

    enum CodingKeys: String, CodingKey {
        case result
        case pointsAwarded = "points_awarded"
    }
}

/// Rareza calculada por puntos de átomo del usuario.
enum AtomRarity: String, CaseIterable, Hashable {
    case comun, raro, epico, legendario

    static func forPoints(_ points: Int) -> AtomRarity {
        switch points {
        case 0..<50:       return .comun
        case 50..<150:     return .raro
        case 150..<300:    return .epico
        default:           return .legendario
        }
    }

    var label: String {
        switch self {
        case .comun:      return "Común"
        case .raro:       return "Raro"
        case .epico:      return "Épico"
        case .legendario: return "Legendario"
        }
    }
}
