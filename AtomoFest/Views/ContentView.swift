import SwiftUI

struct ContentView: View {
    let currentUserId: UUID
    @EnvironmentObject var features: AppFeatures

    var body: some View {
        TabView {
            HomeView(currentUserId: currentUserId)
                .tabItem { Label("Inicio", systemImage: "house.fill") }

            FeedView(currentUserId: currentUserId)
                .tabItem { Label("Feed", systemImage: "photo.on.rectangle.angled") }

            SnapshotsView(currentUserId: currentUserId)
                .tabItem { Label("Capturar", systemImage: "camera.aperture") }

            if features.partyEnabled {
                PartyHubView(currentUserId: currentUserId)
                    .tabItem { Label("Fiesta", systemImage: "sparkles") }
            }

            ProfileView(currentUserId: currentUserId)
                .tabItem { Label("Perfil", systemImage: "person.crop.circle") }
        }
        .tint(.atomoPurple)
        .toolbarBackground(Color.atomoBlack, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .task { await features.reload() }
    }
}
