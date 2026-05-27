import Foundation

@MainActor
final class SongRequestsViewModel: ObservableObject {
    @Published var songs: [SongRequestAggregate] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    private let service = SongRequestService()

    func load(currentUserId: UUID?) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            songs = try await service.fetchAggregates(currentUserId: currentUserId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func add(title: String, artist: String, userId: UUID) async {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else {
            errorMessage = "Pon al menos un título."
            return
        }
        do {
            _ = try await service.add(userId: userId, title: cleanTitle, artist: artist.isEmpty ? nil : artist)
            successMessage = "¡Canción enviada!"
            await tryCompleteSongChallenge()
            await load(currentUserId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleVote(song: SongRequestAggregate, userId: UUID) async {
        do {
            if song.userVoted {
                try await service.unvote(songId: song.id, userId: userId)
            } else {
                try await service.vote(songId: song.id, userId: userId)
            }
            await load(currentUserId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateStatus(song: SongRequestAggregate, status: SongStatus, currentUserId: UUID?) async {
        do {
            try await service.updateStatus(songId: song.id, status: status)
            await load(currentUserId: currentUserId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Best-effort: auto-marca el reto "Pide una canción" si existe.
    private func tryCompleteSongChallenge() async {
        let challengeService = ChallengeService()
        if let challenge = (try? await challengeService.fetchActive())?
            .first(where: { $0.challengeType == "auto_song" }) {
            try? await challengeService.complete(challengeId: challenge.id)
        }
    }
}
