import Foundation

@MainActor
final class ChallengesViewModel: ObservableObject {
    @Published var challenges: [Challenge] = []
    @Published var completions: [UserChallenge] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    private let service = ChallengeService()

    func load(userId: UUID) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        async let a = service.fetchActive()
        async let b = service.fetchMyCompletions(userId: userId)
        challenges = (try? await a) ?? []
        completions = (try? await b) ?? []
    }

    func isCompleted(_ challenge: Challenge) -> Bool {
        completions.contains(where: { $0.challengeId == challenge.id && $0.isCompleted })
    }

    func completeManual(_ challenge: Challenge, userId: UUID) async {
        if isCompleted(challenge) { return }
        do {
            try await service.complete(challengeId: challenge.id)
            successMessage = "+\(challenge.points) puntos — ¡reto completado!"
            await load(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
