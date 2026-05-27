import SwiftUI

/// Decide entre mostrar las pantallas de auth o el flujo principal.
struct AuthGateView: View {
    @StateObject private var auth = AuthViewModel()

    var body: some View {
        Group {
            switch auth.state {
            case .loading:
                ProgressView("Cargando Átomo Fest…")
                    .progressViewStyle(.circular)

            case .signedOut:
                LoginView()
                    .environmentObject(auth)

            case .signedIn(let userId):
                ContentView(currentUserId: userId)
                    .environmentObject(auth)
            }
        }
        .animation(.default, value: auth.state)
    }
}
