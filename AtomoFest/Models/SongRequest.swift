import Foundation

enum SongStatus: String, Codable, CaseIterable {
    case pending  = "pending"
    case accepted = "accepted"
    case played   = "played"
    case rejected = "rejected"

    var label: String {
        switch self {
        case .pending:  return "Pendiente"
        case .accepted: return "Aceptada"
        case .played:   return "Sonó"
        case .rejected: return "Rechazada"
        }
    }
}

struct SongRequest: Identifiable, Codable, Hashable {
    let id: UUID
    let userId: UUID?
    var title: String
    var artist: String?
    var status: String
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id, title, artist, status
        case userId = "user_id"
        case createdAt = "created_at"
    }

    var statusEnum: SongStatus { SongStatus(rawValue: status) ?? .pending }
}

/// Agregado: canción + votos + si el usuario ya votó.
struct SongRequestAggregate: Identifiable, Hashable {
    let song: SongRequest
    let voteCount: Int
    let userVoted: Bool
    var id: UUID { song.id }
}
