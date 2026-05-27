import Foundation

@MainActor
final class AftermovieViewModel: ObservableObject {
    @Published var totalPhotos: Int = 0
    @Published var topSong: SongRequestAggregate?
    @Published var topPhrase: NightPhraseAggregate?
    @Published var viralPosts: [ViralPostEntry] = []
    @Published var topActiveUsers: [LeaderboardEntry] = []
    @Published var myPhotos: [PhotoPost] = []
    @Published var myCompletedChallenges: Int = 0
    @Published var myPoints: Int = 0
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let photo = PhotoService()
    private let song  = SongRequestService()
    private let phrase = NightPhraseService()
    private let leaderboard = LeaderboardService()
    private let challenge = ChallengeService()
    private let profile = ProfileService()

    func load(userId: UUID) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }

        async let _allPosts: [PhotoPost] = photo.fetchPosts(limit: 1000)
        async let _topSong = topSong(userId: userId)
        async let _topPhrase = (try? phrase.topPhrase()) ?? nil
        async let _viral = (try? leaderboard.fetchViral(limit: 6)) ?? []
        async let _topActive = (try? leaderboard.fetch(kind: .reactions, limit: 5)) ?? []
        async let _myPhotos: [PhotoPost] = photo.fetchMyPosts(userId: userId)
        async let _myCompleted = (try? challenge.myCompletedCount(userId: userId)) ?? 0
        async let _profile = try? profile.fetchOrCreateMyProfile()

        let posts = (try? await _allPosts) ?? []
        totalPhotos = posts.count
        topSong     = await _topSong
        topPhrase   = await _topPhrase
        viralPosts  = await _viral
        topActiveUsers = await _topActive
        myPhotos    = (try? await _myPhotos) ?? []
        myCompletedChallenges = await _myCompleted
        myPoints    = (await _profile)?.atomPoints ?? 0
    }

    private func topSong(userId: UUID?) async -> SongRequestAggregate? {
        let aggregates = (try? await song.fetchAggregates(currentUserId: userId)) ?? []
        return aggregates.first
    }
}
