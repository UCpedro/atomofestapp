import Foundation

@MainActor
final class PollsViewModel: ObservableObject {
    @Published var polls: [PollAggregate] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    private let service = PollService()
    private let category: String?

    init(category: String? = "main") {
        self.category = category
    }

    func load(currentUserId: UUID?) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            polls = try await service.fetchAggregates(category: category, currentUserId: currentUserId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func vote(pollId: UUID, optionId: UUID, userId: UUID) async {
        if let idx = polls.firstIndex(where: { $0.id == pollId }) {
            let current = polls[idx]
            var newCounts = current.votesByOption
            newCounts[optionId, default: 0] += 1
            polls[idx] = PollAggregate(
                poll: current.poll, options: current.options,
                votesByOption: newCounts, userVotedOptionId: optionId
            )
        }
        do {
            try await service.vote(pollId: pollId, optionId: optionId, userId: userId)
        } catch {
            errorMessage = error.localizedDescription
            await load(currentUserId: userId)
        }
    }

    func createPoll(question: String, optionsRaw: String, adminId: UUID) async {
        let options = optionsRaw.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        guard options.count >= 2 else {
            errorMessage = "Pon al menos 2 opciones separadas por coma."
            return
        }
        do {
            try await service.createPoll(question: question, category: category, options: options, adminId: adminId)
            successMessage = "Votación creada."
            await load(currentUserId: adminId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func closePoll(pollId: UUID, currentUserId: UUID?) async {
        do {
            try await service.setActive(pollId: pollId, isActive: false)
            await load(currentUserId: currentUserId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
