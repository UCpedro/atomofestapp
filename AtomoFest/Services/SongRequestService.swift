import Foundation
import Supabase

struct SongRequestService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    func fetchAggregates(currentUserId: UUID?) async throws -> [SongRequestAggregate] {
        struct VoteRow: Decodable { let song_request_id: UUID; let user_id: UUID }

        async let songsCall: [SongRequest] = client.from("song_requests").select()
            .order("created_at", ascending: false).execute().value
        async let votesCall: [VoteRow] = client.from("song_request_votes").select("song_request_id,user_id").execute().value

        let songs = (try? await songsCall) ?? []
        let votes = (try? await votesCall) ?? []
        var counts: [UUID: Int] = [:]
        var userVotes = Set<UUID>()
        for v in votes {
            counts[v.song_request_id, default: 0] += 1
            if v.user_id == currentUserId { userVotes.insert(v.song_request_id) }
        }
        return songs
            .map { SongRequestAggregate(song: $0, voteCount: counts[$0.id] ?? 0, userVoted: userVotes.contains($0.id)) }
            .sorted { $0.voteCount > $1.voteCount }
    }

    func add(userId: UUID, title: String, artist: String?) async throws -> SongRequest {
        struct Insert: Encodable {
            let user_id: UUID
            let title: String
            let artist: String?
        }
        return try await client.from("song_requests")
            .insert(Insert(user_id: userId, title: title, artist: artist), returning: .representation)
            .select().single().execute().value
    }

    func vote(songId: UUID, userId: UUID) async throws {
        struct Insert: Encodable { let song_request_id: UUID; let user_id: UUID }
        try await client.from("song_request_votes")
            .insert(Insert(song_request_id: songId, user_id: userId))
            .execute()
    }

    func unvote(songId: UUID, userId: UUID) async throws {
        try await client.from("song_request_votes").delete()
            .eq("song_request_id", value: songId)
            .eq("user_id", value: userId)
            .execute()
    }

    func updateStatus(songId: UUID, status: SongStatus) async throws {
        struct Patch: Encodable { let status: String }
        try await client.from("song_requests").update(Patch(status: status.rawValue))
            .eq("id", value: songId).execute()
    }

    func totalRequestsCount() async throws -> Int {
        let response = try await client.from("song_requests").select("id", head: true, count: .exact).execute()
        return response.count ?? 0
    }

    func mySongs(userId: UUID) async throws -> [SongRequest] {
        try await client.from("song_requests").select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: false)
            .execute().value
    }
}
