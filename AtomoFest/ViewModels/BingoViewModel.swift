import Foundation

@MainActor
final class BingoViewModel: ObservableObject {
    @Published var tiles: [BingoTile] = []
    @Published var progress: [UserBingoTile] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service = BingoService()

    var checkedCount: Int { progress.filter { $0.isChecked }.count }
    var hasFullCard: Bool { tiles.count > 0 && checkedCount == tiles.count }

    func isChecked(_ tile: BingoTile) -> Bool {
        progress.first(where: { $0.tileId == tile.id })?.isChecked ?? false
    }

    func load(userId: UUID) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        async let a = service.fetchTiles()
        async let b = service.fetchMyProgress(userId: userId)
        tiles = (try? await a) ?? []
        progress = (try? await b) ?? []
    }

    func toggle(_ tile: BingoTile, userId: UUID) async {
        let next = !isChecked(tile)
        do {
            try await service.toggle(tileId: tile.id, userId: userId, isChecked: next)
            await load(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
