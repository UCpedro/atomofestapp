import Foundation

struct Coupon: Identifiable, Codable, Hashable {
    let id: UUID
    let userId: UUID?
    var title: String
    var code: String
    var isRedeemed: Bool
    var redeemedAt: Date?
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case title
        case code
        case isRedeemed = "is_redeemed"
        case redeemedAt = "redeemed_at"
        case createdAt = "created_at"
    }
}

extension Coupon {
    /// Títulos por defecto que se siembran al usuario la primera vez.
    static let defaultTitles: [String] = [
        "Bebida 1",
        "Bebida 2",
        "Shot sorpresa"
    ]

    static func makeCode() -> String {
        let chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        let suffix = String((0..<4).compactMap { _ in chars.randomElement() })
        return "ATOMO-\(suffix)"
    }
}
