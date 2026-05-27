import Foundation

/// Resumen agregado de la "energía" del evento. Se calcula client-side a partir
/// de contadores en distintas tablas (foto, reacciones, votos, etc).
struct EnergySummary: Hashable {
    var totalPhotos: Int
    var totalReactions: Int
    var totalVotes: Int
    var totalSongRequests: Int
    var totalCompletedChallenges: Int

    var energyScore: Int {
        let raw = totalPhotos * 2
            + totalReactions
            + totalVotes * 2
            + totalSongRequests * 3
            + totalCompletedChallenges * 5
        return min(100, raw)
    }

    var milestone: EnergyMilestone {
        EnergyMilestone.allCases.last { energyScore >= $0.threshold } ?? .none
    }

    static let zero = EnergySummary(
        totalPhotos: 0, totalReactions: 0, totalVotes: 0,
        totalSongRequests: 0, totalCompletedChallenges: 0
    )
}

enum EnergyMilestone: Int, CaseIterable, Hashable {
    case none, previa, fiesta, legendaria, maximo

    var threshold: Int {
        switch self {
        case .none:       return 0
        case .previa:     return 25
        case .fiesta:     return 50
        case .legendaria: return 75
        case .maximo:     return 100
        }
    }

    var label: String {
        switch self {
        case .none:       return "Calentando motores"
        case .previa:     return "Se prende la previa"
        case .fiesta:     return "Modo fiesta"
        case .legendaria: return "Noche legendaria"
        case .maximo:     return "Átomo máximo"
        }
    }

    var symbol: String {
        switch self {
        case .none:       return "moon.zzz"
        case .previa:     return "sparkles"
        case .fiesta:     return "music.note"
        case .legendaria: return "flame.fill"
        case .maximo:     return "atom"
        }
    }
}
