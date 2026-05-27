import Foundation

/// Las encuestas rápidas son polls con `category = 'quick_survey'`.
/// Esta alias mantiene el dominio explícito en el código.
typealias QuickSurvey = Poll

extension Poll {
    static let quickSurveyCategory = "quick_survey"
    var isQuickSurvey: Bool { category == Self.quickSurveyCategory }
}

typealias SurveyOption = PollOption
