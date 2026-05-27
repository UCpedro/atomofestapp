import SwiftUI

@main
struct AtomoFestApp: App {
    @StateObject private var features = AppFeatures()

    var body: some Scene {
        WindowGroup {
            AuthGateView()
                .environmentObject(features)
                .preferredColorScheme(.dark)
                .tint(.atomoPurple)
                .task { await features.load() }
        }
    }
}
