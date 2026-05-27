import SwiftUI

struct LeaderboardView: View {
    @StateObject private var vm = LeaderboardViewModel()
    @State private var selected: Tab = .photos

    enum Tab: String, CaseIterable, Identifiable {
        case photos = "Fotos"
        case reactions = "Reacciones"
        case challenges = "Retos"
        case viral = "Viral"
        var id: String { rawValue }
    }

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            VStack(spacing: 12) {
                Picker("", selection: $selected) {
                    ForEach(Tab.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top, 8)

                ScrollView {
                    LazyVStack(spacing: 10) {
                        if vm.isLoading {
                            ProgressView().tint(.atomoPurple).padding()
                        } else {
                            content
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Ranking")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task { await vm.load() }
        .refreshable { await vm.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch selected {
        case .photos:     entryList(vm.photos,     metric: "fotos") { $0.totalPhotos ?? 0 }
        case .reactions:  entryList(vm.reactions,  metric: "reacciones") { $0.totalReactionsReceived ?? 0 }
        case .challenges: entryList(vm.challenges, metric: "retos") { $0.completedChallenges ?? 0 }
        case .viral:      viralList
        }
    }

    private func entryList(_ entries: [LeaderboardEntry], metric: String, score: @escaping (LeaderboardEntry) -> Int) -> some View {
        ForEach(Array(entries.enumerated()), id: \.element.id) { idx, entry in
            HStack {
                Text("#\(idx + 1)")
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(idx < 3 ? Color.atomoPink : Color.atomoTextDim)
                    .frame(width: 36, alignment: .leading)
                avatar(entry.avatarURL)
                VStack(alignment: .leading) {
                    Text(entry.displayName ?? "Átomo").foregroundStyle(Color.atomoText)
                    Text("\(score(entry)) \(metric)").font(.caption).foregroundStyle(Color.atomoTextDim)
                }
                Spacer()
            }
            .padding()
            .background(Color.atomoCard, in: .rect(cornerRadius: 12))
        }
    }

    private var viralList: some View {
        ForEach(vm.viral) { post in
            HStack(spacing: 12) {
                AsyncImage(url: URL(string: post.imageURL)) { phase in
                    switch phase {
                    case .success(let img): img.resizable().scaledToFill()
                    default: Color.atomoElevated
                    }
                }
                .frame(width: 70, height: 70)
                .clipShape(.rect(cornerRadius: 10))

                VStack(alignment: .leading) {
                    Text(post.displayName ?? "Átomo").foregroundStyle(Color.atomoText)
                    Text("\(post.totalReactions) reacciones").font(.caption).foregroundStyle(Color.atomoTextDim)
                }
                Spacer()
            }
            .padding()
            .background(Color.atomoCard, in: .rect(cornerRadius: 12))
        }
    }

    private func avatar(_ urlString: String?) -> some View {
        Group {
            if let s = urlString, let url = URL(string: s) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img): img.resizable().scaledToFill()
                    default: Color.atomoElevated
                    }
                }
            } else {
                Color.atomoElevated.overlay(Image(systemName: "person.fill").foregroundStyle(Color.atomoTextDim))
            }
        }
        .frame(width: 44, height: 44)
        .clipShape(.circle)
    }
}
