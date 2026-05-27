import Foundation
import UIKit

@MainActor
final class TimeCapsuleViewModel: ObservableObject {
    @Published var capsules: [TimeCapsule] = []
    @Published var mine: [TimeCapsule] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    private let service = TimeCapsuleService()

    var unlockedCapsules: [TimeCapsule] { capsules.filter { $0.isUnlocked } }

    func load(userId: UUID) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        async let a = service.fetchVisible()
        async let b = service.fetchMine(userId: userId)
        capsules = (try? await a) ?? []
        mine = (try? await b) ?? []
    }

    func add(userId: UUID, message: String, image: UIImage?) async {
        let cleanMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanMessage.isEmpty || image != nil else {
            errorMessage = "Escribe un mensaje o adjunta una foto."
            return
        }
        do {
            _ = try await service.add(
                userId: userId,
                message: cleanMessage.isEmpty ? nil : cleanMessage,
                image: image,
                unlockAt: TimeCapsuleService.defaultUnlockDate()
            )
            successMessage = "Cápsula guardada. Se abrirá mañana al mediodía."
            await load(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ capsule: TimeCapsule, userId: UUID) async {
        do {
            try await service.delete(capsule)
            await load(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
