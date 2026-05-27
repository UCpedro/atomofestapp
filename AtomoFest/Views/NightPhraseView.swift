import SwiftUI

struct NightPhraseView: View {
    let currentUserId: UUID
    @State private var phrases: [NightPhraseAggregate] = []
    @State private var myPhrase: NightPhrase?
    @State private var draft = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var successMessage: String?

    private let service = NightPhraseService()

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    composerCard
                    Text("Top frases").font(.headline).foregroundStyle(Color.atomoText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if isLoading && phrases.isEmpty {
                        ProgressView().tint(.atomoPurple).padding()
                    } else if phrases.isEmpty {
                        EmptyStateView(symbol: "quote.bubble",
                                       title: "Sin frases todavía",
                                       subtitle: "Comparte la primera.")
                    } else {
                        ForEach(phrases) { agg in
                            phraseRow(agg)
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Frase de la noche")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task { await load() }
        .refreshable { await load() }
        .alert("Aviso", isPresented: Binding(
            get: { errorMessage != nil || successMessage != nil },
            set: { if !$0 { errorMessage = nil; successMessage = nil } }
        )) { Button("OK") { errorMessage = nil; successMessage = nil } }
        message: { Text(errorMessage ?? successMessage ?? "") }
    }

    private var composerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Mi frase de la noche", systemImage: "quote.bubble.fill")
                .font(.subheadline.weight(.semibold)).foregroundStyle(Color.atomoText)
            TextField("Máx 120 caracteres…", text: $draft, axis: .vertical)
                .lineLimit(2...4)
                .padding(12)
                .background(Color.atomoCard, in: .rect(cornerRadius: 10))
                .foregroundStyle(Color.atomoText)
                .onChange(of: draft) { _, newValue in
                    if newValue.count > 120 { draft = String(newValue.prefix(120)) }
                }
            HStack {
                Text("\(draft.count)/120")
                    .font(.caption2).foregroundStyle(Color.atomoTextDim)
                Spacer()
                if myPhrase != nil {
                    Button(role: .destructive) {
                        Task { await deleteMine() }
                    } label: { Text("Borrar").font(.caption.weight(.bold)) }
                }
                Button {
                    Task { await save() }
                } label: {
                    Text(myPhrase == nil ? "Publicar" : "Actualizar")
                        .bold().padding(.horizontal, 16).padding(.vertical, 8)
                        .background(LinearGradient.atomoBrand, in: .capsule)
                        .foregroundStyle(.white)
                }
                .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.atomoPurple.opacity(0.3)))
    }

    private func phraseRow(_ agg: NightPhraseAggregate) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading) {
                Text("“\(agg.phrase.text)”")
                    .italic()
                    .foregroundStyle(Color.atomoText)
            }
            Spacer()
            Button {
                if !agg.userVoted { Task { await vote(agg) } }
            } label: {
                VStack(spacing: 2) {
                    Image(systemName: agg.userVoted ? "hand.thumbsup.fill" : "hand.thumbsup")
                        .foregroundStyle(agg.userVoted ? Color.atomoPink : Color.atomoTextDim)
                    Text("\(agg.voteCount)").font(.caption.weight(.bold)).foregroundStyle(Color.atomoText)
                }
            }
            .buttonStyle(.plain)
            .disabled(agg.userVoted)
        }
        .padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 12))
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        phrases = (try? await service.fetchAggregates(currentUserId: currentUserId)) ?? []
        myPhrase = try? await service.myPhrase(userId: currentUserId)
        if let myPhrase, draft.isEmpty { draft = myPhrase.text }
    }

    private func save() async {
        do {
            _ = try await service.upsert(userId: currentUserId, text: draft.trimmingCharacters(in: .whitespaces))
            successMessage = "Frase guardada."
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func deleteMine() async {
        do {
            try await service.deleteMine(userId: currentUserId)
            draft = ""
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func vote(_ agg: NightPhraseAggregate) async {
        do {
            try await service.vote(phraseId: agg.id, userId: currentUserId)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
