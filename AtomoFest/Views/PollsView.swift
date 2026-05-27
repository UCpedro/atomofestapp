import SwiftUI

struct PollsView: View {
    let currentUserId: UUID
    let isAdmin: Bool
    @StateObject private var vm = PollsViewModel(category: "main")
    @State private var showCreate = false
    @State private var draftQuestion = ""
    @State private var draftOptions = ""

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            ScrollView {
                LazyVStack(spacing: 14) {
                    if vm.isLoading && vm.polls.isEmpty {
                        ProgressView().tint(.atomoPurple).padding(.top, 40)
                    } else if vm.polls.isEmpty {
                        EmptyStateView(symbol: "checkmark.seal", title: "Sin votaciones",
                                       subtitle: "Aún no hay votaciones activas.")
                            .padding(.top, 40)
                    } else {
                        ForEach(vm.polls) { poll in
                            PollCard(
                                aggregate: poll,
                                isAdmin: isAdmin,
                                onVote: { optionId in
                                    Task { await vm.vote(pollId: poll.id, optionId: optionId, userId: currentUserId) }
                                },
                                onClose: {
                                    Task { await vm.closePoll(pollId: poll.id, currentUserId: currentUserId) }
                                }
                            )
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Votaciones")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            if isAdmin {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showCreate = true } label: { Image(systemName: "plus.circle.fill") }
                }
            }
        }
        .task { await vm.load(currentUserId: currentUserId) }
        .refreshable { await vm.load(currentUserId: currentUserId) }
        .sheet(isPresented: $showCreate) { createSheet }
        .alert("Aviso", isPresented: Binding(
            get: { vm.errorMessage != nil || vm.successMessage != nil },
            set: { if !$0 { vm.errorMessage = nil; vm.successMessage = nil } }
        )) {
            Button("OK") { vm.errorMessage = nil; vm.successMessage = nil }
        } message: {
            Text(vm.errorMessage ?? vm.successMessage ?? "")
        }
    }

    private var createSheet: some View {
        NavigationStack {
            Form {
                Section("Pregunta") {
                    TextField("¿Mejor outfit?", text: $draftQuestion)
                }
                Section("Opciones (separadas por coma)") {
                    TextField("Opción A, Opción B, Opción C", text: $draftOptions, axis: .vertical)
                        .lineLimit(2...5)
                }
                Section {
                    Button("Crear") {
                        Task {
                            await vm.createPoll(question: draftQuestion, optionsRaw: draftOptions, adminId: currentUserId)
                            draftQuestion = ""; draftOptions = ""
                            showCreate = false
                        }
                    }
                    .disabled(draftQuestion.isEmpty || draftOptions.isEmpty)
                }
            }
            .navigationTitle("Nueva votación")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct PollCard: View {
    let aggregate: PollAggregate
    let isAdmin: Bool
    let onVote: (UUID) -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(aggregate.poll.question)
                    .font(.headline)
                    .foregroundStyle(Color.atomoText)
                Spacer()
                if isAdmin {
                    Menu {
                        Button(role: .destructive, action: onClose) {
                            Label("Cerrar votación", systemImage: "lock.fill")
                        }
                    } label: {
                        Image(systemName: "ellipsis").foregroundStyle(Color.atomoTextDim)
                    }
                }
            }
            ForEach(aggregate.options) { option in
                optionRow(option: option)
            }
            HStack {
                Text("\(aggregate.totalVotes) votos").font(.caption).foregroundStyle(Color.atomoTextDim)
                Spacer()
                if aggregate.hasVoted {
                    Label("Ya votaste", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(Color.atomoBlue)
                }
            }
        }
        .padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.atomoPurple.opacity(0.25)))
    }

    @ViewBuilder
    private func optionRow(option: PollOption) -> some View {
        let pct = aggregate.percentage(for: option.id)
        let chosen = aggregate.userVotedOptionId == option.id
        Button {
            if !aggregate.hasVoted { onVote(option.id) }
        } label: {
            ZStack(alignment: .leading) {
                GeometryReader { geo in
                    RoundedRectangle(cornerRadius: 10)
                        .fill(LinearGradient.atomoBrand)
                        .frame(width: aggregate.hasVoted ? geo.size.width * CGFloat(pct / 100.0) : 0)
                        .opacity(0.35)
                        .animation(.easeInOut(duration: 0.4), value: pct)
                }
                HStack {
                    Image(systemName: chosen ? "largecircle.fill.circle" : "circle")
                        .foregroundStyle(chosen ? Color.atomoPurple : Color.atomoTextDim)
                    Text(option.text).foregroundStyle(Color.atomoText)
                    Spacer()
                    if aggregate.hasVoted {
                        Text("\(Int(pct))%")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Color.atomoTextDim)
                    }
                }
                .padding(.horizontal, 12)
            }
            .frame(minHeight: 44)
            .background(Color.atomoElevated, in: .rect(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .disabled(aggregate.hasVoted)
    }
}
