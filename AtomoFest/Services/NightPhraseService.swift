import Foundation
import Supabase

struct NightPhraseService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    func fetchAggregates(currentUserId: UUID?) async throws -> [NightPhraseAggregate] {
        struct VoteRow: Decodable { let phrase_id: UUID; let user_id: UUID }

        async let phrasesCall: [NightPhrase] = client.from("night_phrases").select()
            .order("created_at", ascending: false).execute().value
        async let votesCall: [VoteRow] = client.from("night_phrase_votes").select("phrase_id,user_id").execute().value

        let phrases = (try? await phrasesCall) ?? []
        let votes   = (try? await votesCall) ?? []
        var counts: [UUID: Int] = [:]
        var userVotes = Set<UUID>()
        for v in votes {
            counts[v.phrase_id, default: 0] += 1
            if v.user_id == currentUserId { userVotes.insert(v.phrase_id) }
        }
        return phrases
            .map { NightPhraseAggregate(phrase: $0, voteCount: counts[$0.id] ?? 0, userVoted: userVotes.contains($0.id)) }
            .sorted { $0.voteCount > $1.voteCount }
    }

    func myPhrase(userId: UUID) async throws -> NightPhrase? {
        let rows: [NightPhrase] = try await client.from("night_phrases").select()
            .eq("user_id", value: userId).limit(1)
            .execute().value
        return rows.first
    }

    @discardableResult
    func upsert(userId: UUID, text: String) async throws -> NightPhrase {
        struct Up: Encodable { let user_id: UUID; let text: String }
        return try await client.from("night_phrases")
            .upsert(Up(user_id: userId, text: text), onConflict: "user_id", returning: .representation)
            .select().single().execute().value
    }

    func deleteMine(userId: UUID) async throws {
        try await client.from("night_phrases").delete()
            .eq("user_id", value: userId).execute()
    }

    func vote(phraseId: UUID, userId: UUID) async throws {
        struct Insert: Encodable { let phrase_id: UUID; let user_id: UUID }
        try await client.from("night_phrase_votes")
            .insert(Insert(phrase_id: phraseId, user_id: userId))
            .execute()
    }

    func topPhrase() async throws -> NightPhraseAggregate? {
        let all = try await fetchAggregates(currentUserId: nil)
        return all.first
    }
}
