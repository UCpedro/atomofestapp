import Foundation
import Supabase

struct PollService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    func fetchPolls(category: String? = nil, onlyActive: Bool = true) async throws -> [Poll] {
        var query = client.from("polls").select()
        if onlyActive { query = query.eq("is_active", value: true) }
        if let category { query = query.eq("category", value: category) }
        return try await query.order("created_at", ascending: false).execute().value
    }

    func fetchOptions(for pollId: UUID) async throws -> [PollOption] {
        try await client.from("poll_options").select()
            .eq("poll_id", value: pollId)
            .order("created_at", ascending: true)
            .execute().value
    }

    func fetchVotes(for pollId: UUID) async throws -> [PollVote] {
        try await client.from("poll_votes").select()
            .eq("poll_id", value: pollId)
            .execute().value
    }

    /// Construye en memoria el agregado (poll + opciones + conteos + voto del usuario).
    func fetchAggregates(category: String? = nil, currentUserId: UUID?) async throws -> [PollAggregate] {
        let polls = try await fetchPolls(category: category, onlyActive: true)
        var aggregates: [PollAggregate] = []
        for poll in polls {
            async let options = fetchOptions(for: poll.id)
            async let votes   = fetchVotes(for: poll.id)
            let opts = (try? await options) ?? []
            let vts  = (try? await votes) ?? []
            var byOption: [UUID: Int] = [:]
            for v in vts { if let oid = v.optionId { byOption[oid, default: 0] += 1 } }
            let userVote = currentUserId.flatMap { uid in vts.first(where: { $0.userId == uid })?.optionId }
            aggregates.append(PollAggregate(poll: poll, options: opts, votesByOption: byOption, userVotedOptionId: userVote))
        }
        return aggregates
    }

    func vote(pollId: UUID, optionId: UUID, userId: UUID) async throws {
        struct Insert: Encodable {
            let poll_id: UUID
            let option_id: UUID
            let user_id: UUID
        }
        try await client.from("poll_votes")
            .insert(Insert(poll_id: pollId, option_id: optionId, user_id: userId))
            .execute()
    }

    func createPoll(question: String, category: String?, options: [String], adminId: UUID) async throws {
        struct PollInsert: Encodable {
            let question: String
            let category: String?
            let is_active: Bool
            let created_by: UUID
        }
        struct OptionInsert: Encodable {
            let poll_id: UUID
            let text: String
        }
        let created: Poll = try await client.from("polls")
            .insert(PollInsert(question: question, category: category, is_active: true, created_by: adminId), returning: .representation)
            .select()
            .single()
            .execute()
            .value
        let payload = options.map { OptionInsert(poll_id: created.id, text: $0) }
        try await client.from("poll_options").insert(payload).execute()
    }

    func setActive(pollId: UUID, isActive: Bool) async throws {
        struct Patch: Encodable { let is_active: Bool }
        try await client.from("polls").update(Patch(is_active: isActive))
            .eq("id", value: pollId).execute()
    }

    func totalVotesCount() async throws -> Int {
        let response = try await client.from("poll_votes").select("id", head: true, count: .exact).execute()
        return response.count ?? 0
    }
}
