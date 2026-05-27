import SwiftUI

struct CommunityRulesView: View {
    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Reglas de la comunidad")
                        .font(.largeTitle.bold())
                        .foregroundStyle(Color.atomoText)

                rule(symbol: "exclamationmark.shield",
                     text: "No subir contenido ofensivo, sexual, violento, discriminatorio o de acoso.")
                rule(symbol: "flag",
                     text: "Las fotos reportadas pueden ser ocultadas o eliminadas por el equipo de moderación.")
                rule(symbol: "person.slash",
                     text: "Puedes bloquear a otros usuarios desde su perfil. No verás más su contenido en el feed.")
                rule(symbol: "trash",
                     text: "Puedes eliminar tus propias publicaciones cuando quieras.")
                rule(symbol: "envelope",
                     text: "Contacto admin: atomofest@example.com")
                rule(symbol: "lock.shield",
                     text: "Tu información personal está protegida bajo nuestras políticas de privacidad. Las fotos se guardan únicamente para mostrar el contenido del evento.")

                    Text("Al usar Átomo Fest aceptas estas reglas. Las infracciones reiteradas pueden derivar en la suspensión de la cuenta.")
                        .font(.footnote)
                        .foregroundStyle(Color.atomoTextDim)
                        .padding(.top, 8)
                }
                .padding()
            }
        }
        .navigationTitle("Comunidad")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func rule(symbol: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .foregroundStyle(LinearGradient.atomoBrand)
                .frame(width: 28)
            Text(text).foregroundStyle(Color.atomoText)
        }
    }
}
