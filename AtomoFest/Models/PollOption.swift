import Foundation

struct PollOption: Identifiable, Codable, Hashable {
    let id: UUID
    let pollId: UUID?
    var text: String

    enum CodingKeys: String, CodingKey {
        case id, text
        case pollId = "poll_id"
    }
}

struct PollVote: Identifiable, Codable, Hashable {
    let id: UUID
    let pollId: UUID?
    let optionId: UUID?
    let userId: UUID?

    enum CodingKeys: String, CodingKey {
        case id
        case pollId = "poll_id"
        case optionId = "option_id"
        case userId = "user_id"
    }
}

/// Agregado en memoria: poll + opciones + total de votos por opción + opción del usuario.
struct PollAggregate: Identifiable, Hashable {
    let poll: Poll
    let options: [PollOption]
    let votesByOption: [UUID: Int]
    let userVotedOptionId: UUID?

    var id: UUID { poll.id }
    var totalVotes: Int { votesByOption.values.reduce(0, +) }
    var hasVoted: Bool { userVotedOptionId != nil }

    func percentage(for optionId: UUID) -> Double {
        let total = totalVotes
        guard total > 0 else { return 0 }
        return Double(votesByOption[optionId] ?? 0) / Double(total) * 100
    }
}
