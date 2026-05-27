import Foundation

struct NightPhrase: Identifiable, Codable, Hashable {
    let id: UUID
    let userId: UUID?
    var text: String
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id, text
        case userId = "user_id"
        case createdAt = "created_at"
    }
}

struct NightPhraseVote: Identifiable, Codable, Hashable {
    let id: UUID
    let phraseId: UUID?
    let userId: UUID?

    enum CodingKeys: String, CodingKey {
        case id
        case phraseId = "phrase_id"
        case userId = "user_id"
    }
}

struct NightPhraseAggregate: Identifiable, Hashable {
    let phrase: NightPhrase
    let voteCount: Int
    let userVoted: Bool
    var id: UUID { phrase.id }
}
