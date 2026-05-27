import SwiftUI

struct AftermovieView: View {
    let currentUserId: UUID
    let mode: Mode
    @StateObject private var vm = AftermovieViewModel()

    enum Mode { case aftermovie, noMeAcuerdo }

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            ScrollView {
                LazyVStack(spacing: 18) {
                    header
                    if vm.isLoading && vm.viralPosts.isEmpty {
                        ProgressView().tint(.atomoPurple).padding()
                    } else {
                        statRow
                        if !vm.viralPosts.isEmpty { topPhotos }
                        if let song = vm.topSong { topSongCard(song) }
                        if let phrase = vm.topPhrase { topPhraseCard(phrase) }
                        if mode == .noMeAcuerdo { myRecapSection }
                        if !vm.topActiveUsers.isEmpty { activeUsersSection }
                    }
                }
                .padding()
            }
        }
        .navigationTitle(mode == .aftermovie ? "Aftermovie" : "No me acuerdo")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task { await vm.load(userId: currentUserId) }
        .refreshable { await vm.load(userId: currentUserId) }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Image(systemName: mode == .aftermovie ? "film.fill" : "questionmark.bubble.fill")
                .font(.system(size: 56))
                .foregroundStyle(LinearGradient.atomoBrand)
            Text(mode == .aftermovie ? "El recap del evento" : "¿Qué pasó anoche?")
                .font(.title2.weight(.heavy))
                .foregroundStyle(Color.atomoText)
            Text(mode == .aftermovie ? "Resumen premium del Átomo Fest" : "Tu memoria personal de la fiesta")
                .font(.subheadline).foregroundStyle(Color.atomoTextDim)
        }
        .padding(.top)
    }

    private var statRow: some View {
        HStack(spacing: 10) {
            statBox(symbol: "photo.stack", value: "\(vm.totalPhotos)", label: "fotos")
            statBox(symbol: "rosette", value: "\(vm.myCompletedChallenges)", label: "retos")
            statBox(symbol: "bolt.fill", value: "\(vm.myPoints)", label: "puntos")
        }
    }

    private func statBox(symbol: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: symbol).foregroundStyle(LinearGradient.atomoBrand)
            Text(value).font(.title3.weight(.heavy)).foregroundStyle(Color.atomoText)
            Text(label).font(.caption).foregroundStyle(Color.atomoTextDim)
        }
        .frame(maxWidth: .infinity).padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 14))
    }

    private var topPhotos: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Top fotos virales").font(.headline).foregroundStyle(Color.atomoText)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(vm.viralPosts) { post in
                        ZStack(alignment: .bottomTrailing) {
                            AsyncImage(url: URL(string: post.imageURL)) { phase in
                                switch phase {
                                case .success(let img): img.resizable().scaledToFill()
                                default: Color.atomoElevated
                                }
                            }
                            .frame(width: 160, height: 200)
                            .clipShape(.rect(cornerRadius: 14))
                            Text("\(post.totalReactions) ❤")
                                .font(.caption.weight(.bold))
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(.black.opacity(0.6), in: .capsule)
                                .foregroundStyle(.white)
                                .padding(6)
                        }
                    }
                }
            }
        }
    }

    private func topSongCard(_ song: SongRequestAggregate) -> some View {
        cardSection(title: "Canción más votada", symbol: "music.note") {
            Text(song.song.title).font(.title3.weight(.bold)).foregroundStyle(Color.atomoText)
            if let artist = song.song.artist { Text(artist).foregroundStyle(Color.atomoTextDim) }
            Text("\(song.voteCount) votos").font(.caption).foregroundStyle(Color.atomoPink)
        }
    }

    private func topPhraseCard(_ phrase: NightPhraseAggregate) -> some View {
        cardSection(title: "Frase ganadora", symbol: "quote.bubble.fill") {
            Text("“\(phrase.phrase.text)”")
                .italic()
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color.atomoText)
            Text("\(phrase.voteCount) votos").font(.caption).foregroundStyle(Color.atomoPink)
        }
    }

    private var myRecapSection: some View {
        cardSection(title: "Mis recuerdos", symbol: "person.crop.circle") {
            Text("\(vm.myPhotos.count) capturas tuyas").foregroundStyle(Color.atomoText)
            Text("\(vm.myCompletedChallenges) retos completados").foregroundStyle(Color.atomoTextDim)
            Text("\(vm.myPoints) puntos acumulados").foregroundStyle(Color.atomoTextDim)
            if !vm.myPhotos.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(vm.myPhotos.prefix(8)) { post in
                            AsyncImage(url: URL(string: post.imageURL)) { phase in
                                switch phase {
                                case .success(let img): img.resizable().scaledToFill()
                                default: Color.atomoElevated
                                }
                            }
                            .frame(width: 90, height: 90)
                            .clipShape(.rect(cornerRadius: 10))
                        }
                    }
                }
            }
        }
    }

    private var activeUsersSection: some View {
        cardSection(title: "Más activos", symbol: "flame.fill") {
            ForEach(vm.topActiveUsers.prefix(5)) { user in
                HStack {
                    Text(user.displayName ?? "Átomo").foregroundStyle(Color.atomoText)
                    Spacer()
                    Text("\(user.totalReactionsReceived ?? 0) ❤")
                        .font(.caption.weight(.bold)).foregroundStyle(Color.atomoPink)
                }
            }
        }
    }

    private func cardSection<C: View>(title: String, symbol: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: symbol)
                .font(.headline).foregroundStyle(Color.atomoText)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.atomoPurple.opacity(0.3)))
    }
}
