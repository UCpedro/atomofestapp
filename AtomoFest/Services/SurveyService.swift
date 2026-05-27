import Foundation

/// Encuestas rápidas: capa fina sobre PollService con la categoría fija.
struct SurveyService {
    private let polls = PollService()

    func fetchQuickSurveys(currentUserId: UUID?) async throws -> [PollAggregate] {
        try await polls.fetchAggregates(category: Poll.quickSurveyCategory, currentUserId: currentUserId)
    }

    func vote(pollId: UUID, optionId: UUID, userId: UUID) async throws {
        try await polls.vote(pollId: pollId, optionId: optionId, userId: userId)
    }

    func createQuickSurvey(question: String, options: [String], adminId: UUID) async throws {
        try await polls.createPoll(question: question, category: Poll.quickSurveyCategory, options: options, adminId: adminId)
    }
}
