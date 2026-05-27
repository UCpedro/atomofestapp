import Foundation
import UIKit

@MainActor
final class SnapshotViewModel: ObservableObject {
    @Published var snapshots: [Snapshot] = []
    @Published var isLoading = false
    @Published var isUploading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    private let service = SnapshotService()

    var count: Int { snapshots.count }
    var limit: Int { SnapshotService.maxPerUser }
    var canAddMore: Bool { count < limit }

    func load(userId: UUID) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            snapshots = try await service.fetchMySnapshots(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func addSnapshot(image: UIImage, caption: String, userId: UUID) async {
        guard canAddMore else {
            errorMessage = AppError.snapshotLimitReached.localizedDescription
            return
        }
        guard let data = image.jpegData(compressionQuality: 0.75) else {
            errorMessage = "No se pudo procesar la imagen."
            return
        }
        isUploading = true
        errorMessage = nil
        do {
            let snap = try await service.addSnapshot(userId: userId, jpegData: data, caption: caption)
            snapshots.insert(snap, at: 0)
            successMessage = "Instantánea guardada (\(snapshots.count)/\(limit))."
        } catch {
            errorMessage = error.localizedDescription
        }
        isUploading = false
    }

    func delete(_ snapshot: Snapshot) async {
        do {
            try await service.deleteSnapshot(snapshot)
            snapshots.removeAll { $0.id == snapshot.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
