import SwiftUI

struct QuickSurveysView: View {
    let currentUserId: UUID
    let isAdmin: Bool
    @StateObject private var vm = QuickSurveysViewModel()
    @State private var showCreate = false
    @State private var draftQuestion = ""
    @State private var draftOptions = ""

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            ScrollView {
                LazyVStack(spacing: 12) {
                    if vm.isLoading && vm.surveys.isEmpty {
                        ProgressView().tint(.atomoPurple).padding()
                    } else if vm.surveys.isEmpty {
                        EmptyStateView(symbol: "bubble.left.and.bubble.right",
                                       title: "Sin encuestas",
                                       subtitle: "Pronto habrá nuevas preguntas.")
                    } else {
                        ForEach(vm.surveys) { survey in
                            QuickSurveyCard(survey: survey) { optionId in
                                Task { await vm.vote(pollId: survey.id, optionId: optionId, userId: currentUserId) }
                            }
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Encuestas rápidas")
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
        .sheet(isPresented: $showCreate) {
            NavigationStack {
                Form {
                    Section("Pregunta") { TextField("¿Cómo va la noche?", text: $draftQuestion) }
                    Section("Opciones (coma)") {
                        TextField("🔥 Encendida, 😎 Tranqui", text: $draftOptions, axis: .vertical).lineLimit(2...4)
                    }
                    Section {
                        Button("Crear") {
                            Task {
                                await vm.create(question: draftQuestion, optionsRaw: draftOptions, adminId: currentUserId)
                                draftQuestion = ""; draftOptions = ""
                                showCreate = false
                            }
                        }
                    }
                }
                .navigationTitle("Nueva encuesta").navigationBarTitleDisplayMode(.inline)
            }
        }
        .alert("Aviso", isPresented: Binding(
            get: { vm.errorMessage != nil || vm.successMessage != nil },
            set: { if !$0 { vm.errorMessage = nil; vm.successMessage = nil } }
        )) { Button("OK") { vm.errorMessage = nil; vm.successMessage = nil } }
        message: { Text(vm.errorMessage ?? vm.successMessage ?? "") }
    }
}

private struct QuickSurveyCard: View {
    let survey: PollAggregate
    let onVote: (UUID) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(survey.poll.question).font(.headline).foregroundStyle(Color.atomoText)
            ForEach(survey.options) { option in
                Button {
                    if !survey.hasVoted { onVote(option.id) }
                } label: {
                    HStack {
                        Text(option.text).foregroundStyle(Color.atomoText)
                        Spacer()
                        if survey.hasVoted {
                            Text("\(Int(survey.percentage(for: option.id)))%")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(Color.atomoPink)
                        }
                    }
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .background(
                        survey.userVotedOptionId == option.id
                            ? AnyShapeStyle(LinearGradient.atomoBrand.opacity(0.25))
                            : AnyShapeStyle(Color.atomoElevated),
                        in: .rect(cornerRadius: 10)
                    )
                }
                .buttonStyle(.plain)
                .disabled(survey.hasVoted)
            }
            Text("\(survey.totalVotes) votos").font(.caption).foregroundStyle(Color.atomoTextDim)
        }
        .padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.atomoPurple.opacity(0.25)))
    }
}
