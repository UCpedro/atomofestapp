import Foundation

@MainActor
final class EnergyMeterViewModel: ObservableObject {
    @Published var summary: EnergySummary = .zero
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service = EnergyService()

    var milestone: EnergyMilestone { summary.milestone }
    var energyScore: Int { summary.energyScore }

    func load() async {
        guard SupabaseConfig.isConfigured else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            summary = try await service.fetchSummary()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
