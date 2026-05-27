import Foundation

@MainActor
final class QuickSurveysViewModel: ObservableObject {
    @Published var surveys: [PollAggregate] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    private let service = SurveyService()

    func load(currentUserId: UUID?) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            surveys = try await service.fetchQuickSurveys(currentUserId: currentUserId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func vote(pollId: UUID, optionId: UUID, userId: UUID) async {
        do {
            try await service.vote(pollId: pollId, optionId: optionId, userId: userId)
            await load(currentUserId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func create(question: String, optionsRaw: String, adminId: UUID) async {
        let options = optionsRaw.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        guard options.count >= 2 else {
            errorMessage = "Mínimo 2 opciones separadas por coma."
            return
        }
        do {
            try await service.createQuickSurvey(question: question, options: options, adminId: adminId)
            successMessage = "Encuesta creada."
            await load(currentUserId: adminId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
