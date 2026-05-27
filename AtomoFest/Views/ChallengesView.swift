import SwiftUI

struct ChallengesView: View {
    let currentUserId: UUID
    @StateObject private var vm = ChallengesViewModel()

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            ScrollView {
                LazyVStack(spacing: 12) {
                    if vm.isLoading && vm.challenges.isEmpty {
                        ProgressView().tint(.atomoPurple).padding(.top, 40)
                    } else if vm.challenges.isEmpty {
                        EmptyStateView(symbol: "rosette", title: "Sin retos activos",
                                       subtitle: "Vuelve más tarde.")
                            .padding(.top, 40)
                    } else {
                        ForEach(vm.challenges) { challenge in
                            ChallengeRow(
                                challenge: challenge,
                                isCompleted: vm.isCompleted(challenge),
                                onComplete: { Task { await vm.completeManual(challenge, userId: currentUserId) } }
                            )
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Retos")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task { await vm.load(userId: currentUserId) }
        .refreshable { await vm.load(userId: currentUserId) }
        .alert("Aviso", isPresented: Binding(
            get: { vm.errorMessage != nil || vm.successMessage != nil },
            set: { if !$0 { vm.errorMessage = nil; vm.successMessage = nil } }
        )) { Button("OK") { vm.errorMessage = nil; vm.successMessage = nil } }
        message: { Text(vm.errorMessage ?? vm.successMessage ?? "") }
    }
}

private struct ChallengeRow: View {
    let challenge: Challenge
    let isCompleted: Bool
    let onComplete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: isCompleted ? "checkmark.seal.fill" : "rosette")
                .font(.title2)
                .foregroundStyle(isCompleted ? Color.green : LinearGradient.atomoBrand.asColor)
            VStack(alignment: .leading, spacing: 2) {
                Text(challenge.title).font(.headline).foregroundStyle(Color.atomoText)
                if let desc = challenge.description {
                    Text(desc).font(.footnote).foregroundStyle(Color.atomoTextDim)
                }
                Text("+\(challenge.points) pts")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.atomoPink)
            }
            Spacer()
            if !isCompleted {
                Button("Hecho") { onComplete() }
                    .buttonStyle(.borderedProminent)
                    .tint(.atomoPurple)
            } else {
                Text("OK").font(.caption.weight(.bold)).foregroundStyle(Color.green)
            }
        }
        .padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.atomoPurple.opacity(0.2)))
        .opacity(isCompleted ? 0.75 : 1)
    }
}

/// Helper para usar el gradiente de marca como Color sólido aproximado en SwiftUI.
extension LinearGradient {
    var asColor: Color { Color.atomoPurple }
}
