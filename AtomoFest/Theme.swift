import SwiftUI

// =============================================================================
// Paleta basada en el logo de Átomo Fest:
// fondo negro, púrpura neón, rosa, azul eléctrico y rojo átomo.
// =============================================================================

extension Color {
    /// Fondo principal — negro casi puro.
    static let atomoBlack     = Color(red: 0.04, green: 0.04, blue: 0.07)
    /// Fondo secundario — usado para tarjetas y secciones.
    static let atomoCard      = Color(red: 0.10, green: 0.08, blue: 0.16)
    /// Fondo de elevación adicional (sheets, alerts).
    static let atomoElevated  = Color(red: 0.13, green: 0.11, blue: 0.20)

    /// Púrpura neón principal — el color "brand".
    static let atomoPurple    = Color(red: 0.72, green: 0.20, blue: 0.95)
    /// Magenta intermedia.
    static let atomoMagenta   = Color(red: 0.91, green: 0.20, blue: 0.70)
    /// Rosa caliente — usado en degradados.
    static let atomoPink      = Color(red: 0.98, green: 0.34, blue: 0.66)
    /// Azul eléctrico — los electrones del átomo.
    static let atomoBlue      = Color(red: 0.26, green: 0.56, blue: 1.00)
    /// Rojo átomo — núcleo y acentos.
    static let atomoRed       = Color(red: 0.97, green: 0.31, blue: 0.36)

    /// Texto principal sobre fondos oscuros.
    static let atomoText      = Color(white: 0.96)
    /// Texto secundario.
    static let atomoTextDim   = Color(white: 0.70)
}

extension LinearGradient {
    /// Degradado característico del logo: púrpura → rosa → azul.
    static let atomoBrand = LinearGradient(
        colors: [.atomoPurple, .atomoMagenta, .atomoBlue],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Versión vertical, más suave, para fondos amplios.
    static let atomoNight = LinearGradient(
        colors: [.atomoBlack, Color(red: 0.10, green: 0.04, blue: 0.18), .atomoBlack],
        startPoint: .top,
        endPoint: .bottom
    )

    /// Degradado pleno del login.
    static let atomoLogin = LinearGradient(
        colors: [
            Color(red: 0.10, green: 0.02, blue: 0.20),
            Color(red: 0.38, green: 0.08, blue: 0.45),
            Color(red: 0.85, green: 0.18, blue: 0.55)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension View {
    /// Aplica un fondo oscuro consistente con la paleta.
    func atomoBackground() -> some View {
        self.background(Color.atomoBlack.ignoresSafeArea())
    }
}
