import Foundation

enum ReactionType: String, CaseIterable, Identifiable {
    case fire, heart, laugh, atom

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .fire:  return "🔥"
        case .heart: return "❤️"
        case .laugh: return "😂"
        case .atom:  return "⚛️"
        }
    }
}

struct PhotoPost: Identifiable, Codable, Hashable {
    let id: UUID
    let userId: UUID?
    var imageURL: String
    var caption: String?
    var reactionFire: Int
    var reactionHeart: Int
    var reactionLaugh: Int
    var reactionAtom: Int
    var isHidden: Bool
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case imageURL = "image_url"
        case caption
        case reactionFire = "reaction_fire"
        case reactionHeart = "reaction_heart"
        case reactionLaugh = "reaction_laugh"
        case reactionAtom = "reaction_atom"
        case isHidden = "is_hidden"
        case createdAt = "created_at"
    }

    func count(for reaction: ReactionType) -> Int {
        switch reaction {
        case .fire:  return reactionFire
        case .heart: return reactionHeart
        case .laugh: return reactionLaugh
        case .atom:  return reactionAtom
        }
    }
}
