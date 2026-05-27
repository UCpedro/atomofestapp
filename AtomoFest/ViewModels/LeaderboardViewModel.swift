import Foundation

@MainActor
final class LeaderboardViewModel: ObservableObject {
    @Published var photos: [LeaderboardEntry] = []
    @Published var reactions: [LeaderboardEntry] = []
    @Published var challenges: [LeaderboardEntry] = []
    @Published var viral: [ViralPostEntry] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service = LeaderboardService()

    func load() async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        async let a = service.fetch(kind: .photos)
        async let b = service.fetch(kind: .reactions)
        async let c = service.fetch(kind: .challenges)
        async let d = service.fetchViral()
        photos     = (try? await a) ?? []
        reactions  = (try? await b) ?? []
        challenges = (try? await c) ?? []
        viral      = (try? await d) ?? []
    }
}
