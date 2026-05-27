import SwiftUI
import PhotosUI

struct ProfileView: View {
    let currentUserId: UUID
    @EnvironmentObject var auth: AuthViewModel
    @EnvironmentObject var features: AppFeatures
    @StateObject private var vm = ProfileViewModel()
    @State private var editingUsername = false
    @State private var draftUsername = ""
    @State private var draftDisplayName = ""
    @State private var picked: PhotosPickerItem?

    @State private var myPhrase: NightPhrase?
    @State private var myCheckIn: CheckIn?
    @State private var myCompletedChallenges = 0
    @State private var myCapsules: [TimeCapsule] = []

    private let phrase = NightPhraseService()
    private let checkInService = CheckInService()
    private let challengeService = ChallengeService()
    private let timeCapsule = TimeCapsuleService()

    var body: some View {
        NavigationStack {
            List {
                if features.partyEnabled { cardSection }
                profileHeaderSection
                if features.partyEnabled { partyStatsSection }
                medalsSection
                photosSection
                snapshotsSection
                communitySection
                signOutSection
            }
            .navigationTitle("Perfil")
            .scrollContentBackground(.hidden)
            .background(LinearGradient.atomoNight.ignoresSafeArea())
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task {
                await vm.load(userId: currentUserId)
                await loadPartyExtras()
            }
            .refreshable {
                await vm.load(userId: currentUserId)
                await loadPartyExtras()
            }
            .alert("Editar nombre", isPresented: $editingUsername) {
                TextField("Usuario", text: $draftUsername)
                TextField("Nombre", text: $draftDisplayName)
                Button("Cancelar", role: .cancel) {}
                Button("Guardar") {
                    Task { await vm.updateUsername(draftUsername, displayName: draftDisplayName) }
                }
            }
            .alert("Aviso", isPresented: Binding(
                get: { vm.errorMessage != nil || vm.successMessage != nil },
                set: { if !$0 { vm.errorMessage = nil; vm.successMessage = nil } }
            )) {
                Button("OK") { vm.errorMessage = nil; vm.successMessage = nil }
            } message: {
                Text(vm.errorMessage ?? vm.successMessage ?? "")
            }
            .onChange(of: picked) { _, newValue in
                Task {
                    if let data = try? await newValue?.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        await vm.uploadAvatar(image: img)
                    }
                }
            }
        }
    }

    private var cardSection: some View {
        Section {
            if let profile = vm.profile {
                CollectibleUserCard(
                    profile: profile,
                    phrase: myPhrase?.text,
                    medalsUnlocked: vm.medals.filter { $0.unlocked }.count,
                    medalsTotal: vm.medals.count
                )
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)
            }
        }
    }

    private var profileHeaderSection: some View {
        Section {
            HStack(spacing: 16) {
                avatar
                VStack(alignment: .leading, spacing: 4) {
                    Text(vm.profile?.displayName ?? "—").font(.title3.bold()).foregroundStyle(Color.atomoText)
                    Text("@\(vm.profile?.username ?? "atomo")")
                        .font(.subheadline).foregroundStyle(Color.atomoTextDim)
                    Label("\(vm.profile?.atomPoints ?? 0) puntos", systemImage: "bolt.fill")
                        .font(.caption).foregroundStyle(.orange)
                }
                Spacer()
                Button {
                    draftUsername = vm.profile?.username ?? ""
                    draftDisplayName = vm.profile?.displayName ?? ""
                    editingUsername = true
                } label: { Image(systemName: "pencil") }
            }
            .padding(.vertical, 6)
            .listRowBackground(Color.atomoCard)

            PhotosPicker(selection: $picked, matching: .images) {
                Label("Cambiar avatar", systemImage: "person.crop.circle.badge.plus")
            }
            .listRowBackground(Color.atomoCard)
        }
    }

    private var partyStatsSection: some View {
        Section("Mi Átomo Fest") {
            HStack {
                Label("Check-in", systemImage: "door.right.hand.open")
                Spacer()
                if let ci = myCheckIn {
                    Text(Self.timeF.string(from: ci.checkedInAt))
                        .foregroundStyle(Color.atomoTextDim)
                } else {
                    NavigationLink("Hacer") { CheckInView(currentUserId: currentUserId) }
                }
            }
            .listRowBackground(Color.atomoCard)

            HStack {
                Label("Retos completados", systemImage: "rosette")
                Spacer()
                Text("\(myCompletedChallenges)").foregroundStyle(Color.atomoTextDim)
            }
            .listRowBackground(Color.atomoCard)

            NavigationLink {
                NightPhraseView(currentUserId: currentUserId)
            } label: {
                HStack {
                    Label("Mi frase de la noche", systemImage: "quote.bubble.fill")
                    Spacer()
                    Text(myPhrase?.text.prefix(30).description ?? "—")
                        .foregroundStyle(Color.atomoTextDim)
                        .lineLimit(1)
                }
            }
            .listRowBackground(Color.atomoCard)

            NavigationLink {
                TimeCapsuleView(currentUserId: currentUserId)
            } label: {
                HStack {
                    Label("Mis cápsulas", systemImage: "hourglass")
                    Spacer()
                    Text("\(myCapsules.count)").foregroundStyle(Color.atomoTextDim)
                }
            }
            .listRowBackground(Color.atomoCard)
        }
    }

    private var avatar: some View {
        Group {
            if let urlStr = vm.profile?.avatarURL, let url = URL(string: urlStr) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img): img.resizable().scaledToFill()
                    default: Color.atomoPurple.opacity(0.3)
                    }
                }
            } else {
                Image(systemName: "person.crop.circle.fill")
                    .resizable().scaledToFit()
                    .foregroundStyle(Color.atomoPurple)
            }
        }
        .frame(width: 64, height: 64)
        .clipShape(.circle)
    }

    private var medalsSection: some View {
        Section("Medallas") {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(vm.medals) { medal in
                        VStack(spacing: 4) {
                            Image(systemName: medal.symbol)
                                .font(.title)
                                .foregroundStyle(medal.unlocked ? .yellow : .gray.opacity(0.4))
                            Text(medal.title).font(.caption2).multilineTextAlignment(.center)
                        }
                        .frame(width: 80).padding(8)
                        .background(Color.atomoElevated, in: .rect(cornerRadius: 10))
                    }
                }
            }
            .listRowBackground(Color.atomoCard)
        }
    }

    private var photosSection: some View {
        Section("Mis fotos (\(vm.myPosts.count))") {
            if vm.myPosts.isEmpty {
                Text("Aún no has publicado fotos.").foregroundStyle(Color.atomoTextDim)
                    .listRowBackground(Color.atomoCard)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(vm.myPosts) { post in
                            AsyncImage(url: URL(string: post.imageURL)) { phase in
                                switch phase {
                                case .success(let img): img.resizable().scaledToFill()
                                default: Color.atomoElevated
                                }
                            }
                            .frame(width: 100, height: 100)
                            .clipShape(.rect(cornerRadius: 8))
                        }
                    }
                }
                .listRowBackground(Color.atomoCard)
            }
        }
    }

    private var snapshotsSection: some View {
        Section("Mis instantáneas (\(vm.mySnapshots.count)/\(SnapshotService.maxPerUser))") {
            if vm.mySnapshots.isEmpty {
                Text("Sin instantáneas todavía.").foregroundStyle(Color.atomoTextDim)
                    .listRowBackground(Color.atomoCard)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(vm.mySnapshots) { snap in
                            AsyncImage(url: URL(string: snap.imageURL)) { phase in
                                switch phase {
                                case .success(let img): img.resizable().scaledToFill()
                                default: Color.atomoElevated
                                }
                            }
                            .frame(width: 80, height: 100)
                            .clipShape(.rect(cornerRadius: 8))
                        }
                    }
                }
                .listRowBackground(Color.atomoCard)
            }
        }
    }

    private var communitySection: some View {
        Section("Comunidad y soporte") {
            NavigationLink { CommunityRulesView() } label: {
                Label("Reglas de la comunidad", systemImage: "doc.text")
            }
            .listRowBackground(Color.atomoCard)
            Link(destination: URL(string: "mailto:atomofest@example.com?subject=Soporte%20Átomo%20Fest")!) {
                Label("Contactar admin", systemImage: "envelope")
            }
            .listRowBackground(Color.atomoCard)
            Link(destination: URL(string: "mailto:atomofest@example.com?subject=Privacidad%20Átomo%20Fest")!) {
                Label("Privacidad", systemImage: "lock.shield")
            }
            .listRowBackground(Color.atomoCard)
        }
    }

    private var signOutSection: some View {
        Section {
            Button(role: .destructive) {
                Task { await auth.signOut() }
            } label: {
                Label("Cerrar sesión", systemImage: "rectangle.portrait.and.arrow.right")
            }
            .listRowBackground(Color.atomoCard)
        }
    }

    private func loadPartyExtras() async {
        guard SupabaseConfig.isConfigured, features.partyEnabled else { return }
        async let _phrase    = phrase.myPhrase(userId: currentUserId)
        async let _checkIn   = checkInService.myCheckIn(userId: currentUserId)
        async let _completed = challengeService.myCompletedCount(userId: currentUserId)
        async let _capsules  = timeCapsule.fetchMine(userId: currentUserId)
        myPhrase = try? await _phrase
        myCheckIn = try? await _checkIn
        myCompletedChallenges = (try? await _completed) ?? 0
        myCapsules = (try? await _capsules) ?? []
    }

    private static let timeF: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "HH:mm"; return f
    }()
}

/// El alert `.listRowBackground` necesita esta extensión menor para que el
/// fondo de lista respete los colores oscuros.
extension Color {
    static let atomoListBG = atomoCard
}
