import SwiftUI

struct SongRequestsView: View {
    let currentUserId: UUID
    let isAdmin: Bool
    @StateObject private var vm = SongRequestsViewModel()
    @State private var showAdd = false
    @State private var draftTitle = ""
    @State private var draftArtist = ""

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            ScrollView {
                LazyVStack(spacing: 12) {
                    if vm.isLoading && vm.songs.isEmpty {
                        ProgressView().tint(.atomoPurple).padding(.top, 40)
                    } else if vm.songs.isEmpty {
                        EmptyStateView(symbol: "music.note", title: "Sin canciones",
                                       subtitle: "Sé el primero en pedir tu tema.")
                            .padding(.top, 40)
                    } else {
                        ForEach(vm.songs) { agg in
                            SongRow(
                                aggregate: agg,
                                isAdmin: isAdmin,
                                onToggleVote: {
                                    Task { await vm.toggleVote(song: agg, userId: currentUserId) }
                                },
                                onStatus: { newStatus in
                                    Task { await vm.updateStatus(song: agg, status: newStatus, currentUserId: currentUserId) }
                                }
                            )
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Pide una canción")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showAdd = true } label: { Image(systemName: "plus.circle.fill") }
            }
        }
        .task { await vm.load(currentUserId: currentUserId) }
        .refreshable { await vm.load(currentUserId: currentUserId) }
        .sheet(isPresented: $showAdd) { addSheet }
        .alert("Aviso", isPresented: Binding(
            get: { vm.errorMessage != nil || vm.successMessage != nil },
            set: { if !$0 { vm.errorMessage = nil; vm.successMessage = nil } }
        )) { Button("OK") { vm.errorMessage = nil; vm.successMessage = nil } }
        message: { Text(vm.errorMessage ?? vm.successMessage ?? "") }
    }

    private var addSheet: some View {
        NavigationStack {
            Form {
                Section("Canción") {
                    TextField("Título", text: $draftTitle)
                    TextField("Artista (opcional)", text: $draftArtist)
                }
                Section {
                    Button("Pedir") {
                        Task {
                            await vm.add(title: draftTitle, artist: draftArtist, userId: currentUserId)
                            draftTitle = ""; draftArtist = ""
                            showAdd = false
                        }
                    }.disabled(draftTitle.isEmpty)
                }
            }
            .navigationTitle("Nueva canción")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct SongRow: View {
    let aggregate: SongRequestAggregate
    let isAdmin: Bool
    let onToggleVote: () -> Void
    let onStatus: (SongStatus) -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(aggregate.song.title)
                    .font(.headline)
                    .foregroundStyle(Color.atomoText)
                if let artist = aggregate.song.artist, !artist.isEmpty {
                    Text(artist).font(.subheadline).foregroundStyle(Color.atomoTextDim)
                }
                statusBadge
            }
            Spacer()
            Button(action: onToggleVote) {
                VStack(spacing: 2) {
                    Image(systemName: aggregate.userVoted ? "heart.fill" : "heart")
                        .foregroundStyle(aggregate.userVoted ? Color.atomoPink : Color.atomoTextDim)
                    Text("\(aggregate.voteCount)").font(.caption.weight(.bold)).foregroundStyle(Color.atomoText)
                }
                .padding(.horizontal, 10).padding(.vertical, 6)
                .background(Color.atomoElevated, in: .rect(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            if isAdmin {
                Menu {
                    ForEach(SongStatus.allCases, id: \.self) { st in
                        Button(st.label) { onStatus(st) }
                    }
                } label: { Image(systemName: "ellipsis").foregroundStyle(Color.atomoTextDim) }
            }
        }
        .padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.atomoPurple.opacity(0.2)))
    }

    private var statusBadge: some View {
        let st = aggregate.song.statusEnum
        let color: Color
        switch st {
        case .pending:  color = .atomoTextDim
        case .accepted: color = .atomoBlue
        case .played:   color = .green
        case .rejected: color = .atomoRed
        }
        return Text(st.label.uppercased())
            .font(.caption2.weight(.heavy))
            .tracking(1)
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background(color.opacity(0.2), in: .capsule)
            .foregroundStyle(color)
    }
}
