import Foundation

/// Medallas locales/mock por ahora. Cuando exista una tabla `medals` en Supabase
/// podemos extender este modelo con CodingKeys y enchufarlo al backend.
struct Medal: Identifiable, Hashable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    var unlocked: Bool
}

extension Medal {
    static let mockCatalog: [Medal] = [
        Medal(id: "first_post",      title: "Primer Átomo",   detail: "Subiste tu primera foto al feed.", symbol: "sparkles",          unlocked: false),
        Medal(id: "ten_snapshots",   title: "Coleccionista",  detail: "Capturaste 10 instantáneas.",       symbol: "camera.aperture",   unlocked: false),
        Medal(id: "first_coupon",    title: "Sed Saciada",    detail: "Canjeaste tu primer cupón.",        symbol: "ticket.fill",       unlocked: false),
        Medal(id: "popular_post",    title: "Viral",          detail: "Una foto tuya con 10+ reacciones.", symbol: "flame.fill",        unlocked: false),
        Medal(id: "good_citizen",    title: "Buen Vecino",    detail: "Reportaste contenido inadecuado.",  symbol: "shield.lefthalf.filled", unlocked: false)
    ]
}
