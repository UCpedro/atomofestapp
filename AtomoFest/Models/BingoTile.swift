import Foundation

struct BingoTile: Identifiable, Codable, Hashable {
    let id: UUID
    var text: String
    var position: Int

    enum CodingKeys: String, CodingKey {
        case id, text, position
    }
}

struct UserBingoTile: Identifiable, Codable, Hashable {
    let id: UUID
    let userId: UUID?
    let tileId: UUID?
    var isChecked: Bool
    var checkedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case tileId = "tile_id"
        case isChecked = "is_checked"
        case checkedAt = "checked_at"
    }
}
