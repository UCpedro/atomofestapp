import SwiftUI

/// Feed público — SOLO LECTURA. Las publicaciones solo se crean desde la
/// pantalla "Instantáneas" capturando con la cámara.
struct FeedView: View {
    let currentUserId: UUID
    @StateObject private var vm = FeedViewModel()

    @State private var reportTarget: PhotoPost?
    @State private var reportReason: String = "Contenido ofensivo"

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.atomoNight.ignoresSafeArea()

                ScrollView {
                    LazyVStack(spacing: 16) {
                        if vm.isLoading && vm.posts.isEmpty {
                            ProgressView().tint(.atomoPurple).padding(.top, 40)
                        } else if vm.posts.isEmpty {
                            EmptyStateView(
                                symbol: "photo.stack",
                                title: "Aún no hay capturas",
                                subtitle: "Ve a Instantáneas y toca CAPTURAR para publicar la primera."
                            )
                            .padding(.top, 40)
                        } else {
                            ForEach(vm.posts) { post in
                                PostCard(
                                    post: post,
                                    isMine: post.userId == currentUserId,
                                    onReact: { reaction in
                                        Task { await vm.react(to: post, with: reaction) }
                                    },
                                    onDelete: {
                                        Task { await vm.deleteOwnPost(post) }
                                    },
                                    onReport: { reportTarget = post },
                                    onHide:   { Task { await vm.hidePost(post) } }
                                )
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Feed")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task { await vm.load(currentUserId: currentUserId) }
            .refreshable { await vm.load(currentUserId: currentUserId) }
            .alert("Reportar publicación", isPresented: Binding(
                get: { reportTarget != nil },
                set: { if !$0 { reportTarget = nil } }
            )) {
                Button("Cancelar", role: .cancel) { reportTarget = nil }
                Button("Enviar", role: .destructive) {
                    if let target = reportTarget {
                        Task {
                            await vm.report(post: target, reason: reportReason, reporterId: currentUserId)
                            reportTarget = nil
                        }
                    }
                }
            } message: {
                Text("¿Por qué quieres reportar este contenido?")
            }
            .alert("Error", isPresented: Binding(
                get: { vm.errorMessage != nil },
                set: { if !$0 { vm.errorMessage = nil } }
            )) {
                Button("OK") { vm.errorMessage = nil }
            } message: {
                Text(vm.errorMessage ?? "")
            }
        }
    }
}

private struct PostCard: View {
    let post: PhotoPost
    let isMine: Bool
    let onReact: (ReactionType) -> Void
    let onDelete: () -> Void
    let onReport: () -> Void
    let onHide: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            AsyncImage(url: URL(string: post.imageURL)) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .failure:
                    Color.atomoCard.overlay(Image(systemName: "exclamationmark.triangle"))
                default:
                    Color.atomoCard.overlay(ProgressView().tint(.atomoPurple))
                }
            }
            .frame(height: 320)
            .clipped()
            .clipShape(.rect(cornerRadius: 14))

            if let caption = post.caption, !caption.isEmpty {
                Text(caption)
                    .font(.subheadline)
                    .foregroundStyle(Color.atomoText)
            }

            HStack(spacing: 10) {
                ForEach(ReactionType.allCases) { reaction in
                    Button { onReact(reaction) } label: {
                        HStack(spacing: 4) {
                            Text(reaction.emoji)
                            Text("\(post.count(for: reaction))")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.atomoText)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.atomoPurple.opacity(0.18), in: .capsule)
                        .overlay(Capsule().stroke(Color.atomoPurple.opacity(0.4)))
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
                Menu {
                    if isMine {
                        Button(role: .destructive, action: onDelete) {
                            Label("Eliminar", systemImage: "trash")
                        }
                    } else {
                        Button(action: onReport) {
                            Label("Reportar", systemImage: "flag")
                        }
                        Button(role: .destructive, action: onHide) {
                            Label("Ocultar (admin)", systemImage: "eye.slash")
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundStyle(Color.atomoTextDim)
                        .padding(8)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18).fill(Color.atomoCard)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18).stroke(Color.atomoPurple.opacity(0.25))
        )
    }
}
