import SwiftUI

struct GroupPhotoView: View {
    let isAdmin: Bool
    @State private var schedule: EventScheduleItem?
    @State private var featuredPost: PhotoPost?
    @State private var now = Date()
    @State private var showAdminSheet = false
    @State private var draftDate = Date().addingTimeInterval(60 * 30)
    @State private var availablePosts: [PhotoPost] = []
    @State private var draftPostId: UUID?
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let service = EventExperienceService()
    private let photo = PhotoService()
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    if let schedule {
                        countdownCard(schedule: schedule)
                    } else if isLoading {
                        ProgressView().tint(.atomoPurple)
                    } else {
                        EmptyStateView(symbol: "person.3.fill", title: "Sin foto grupal programada",
                                       subtitle: isAdmin ? "Configúrala desde el botón +." : "Pronto se programará.")
                    }
                    if let featuredPost {
                        featuredCard(post: featuredPost)
                    }
                    if let errorMessage {
                        Text(errorMessage).font(.footnote).foregroundStyle(Color.atomoRed)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Foto grupal")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            if isAdmin {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdminSheet = true } label: { Image(systemName: "calendar.badge.plus") }
                }
            }
        }
        .task { await load() }
        .refreshable { await load() }
        .onReceive(timer) { _ in now = Date() }
        .sheet(isPresented: $showAdminSheet) { adminSheet }
    }

    private func countdownCard(schedule: EventScheduleItem) -> some View {
        let target = schedule.scheduledAt ?? Date()
        let diff = target.timeIntervalSince(now)
        let isFuture = diff > 0
        let isNow = abs(diff) < 60 * 5

        return VStack(spacing: 14) {
            Image(systemName: "person.3.sequence.fill")
                .font(.system(size: 60))
                .foregroundStyle(LinearGradient.atomoBrand)
            if isFuture {
                Text("Foto grupal en")
                    .font(.headline).foregroundStyle(Color.atomoTextDim)
                Text(Self.formatCountdown(diff))
                    .font(.system(.largeTitle, design: .rounded).weight(.heavy))
                    .foregroundStyle(LinearGradient.atomoBrand)
            } else if isNow {
                Text("¡ES AHORA!").font(.largeTitle.weight(.heavy))
                    .foregroundStyle(LinearGradient.atomoBrand)
            } else {
                Text("Ya pasó").font(.headline).foregroundStyle(Color.atomoTextDim)
            }
            Text(target, style: .date).font(.caption).foregroundStyle(Color.atomoTextDim)
        }
        .frame(maxWidth: .infinity).padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.atomoPurple.opacity(0.3)))
    }

    private func featuredCard(post: PhotoPost) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Foto destacada")
                .font(.headline).foregroundStyle(Color.atomoText)
            AtomoPhotoFrame(date: post.createdAt ?? Date()) {
                AsyncImage(url: URL(string: post.imageURL)) { phase in
                    switch phase {
                    case .success(let img): img.resizable().scaledToFill()
                    default: Color.atomoElevated
                    }
                }
                .frame(height: 280)
                .clipShape(.rect(cornerRadius: 18))
            }
        }
    }

    private var adminSheet: some View {
        NavigationStack {
            Form {
                Section("Cuándo") {
                    DatePicker("Fecha y hora", selection: $draftDate)
                }
                Section("Foto destacada (opcional)") {
                    Picker("Publicación", selection: $draftPostId) {
                        Text("Ninguna").tag(UUID?.none)
                        ForEach(availablePosts) { post in
                            Text(post.caption?.prefix(40).description ?? post.id.uuidString.prefix(6).description)
                                .tag(Optional(post.id))
                        }
                    }
                }
                Section {
                    Button("Guardar") {
                        Task {
                            try? await service.upsertGroupPhotoSchedule(scheduledAt: draftDate, featuredPostId: draftPostId)
                            showAdminSheet = false
                            await load()
                        }
                    }
                }
            }
            .navigationTitle("Programar foto grupal")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func load() async {
        guard SupabaseConfig.isConfigured else { return }
        isLoading = true
        defer { isLoading = false }
        schedule = try? await service.fetchGroupPhotoSchedule()
        availablePosts = (try? await photo.fetchPosts(limit: 50)) ?? []
        if let id = schedule?.featuredPostId {
            featuredPost = availablePosts.first(where: { $0.id == id })
        } else {
            featuredPost = nil
        }
    }

    private static func formatCountdown(_ seconds: TimeInterval) -> String {
        let s = Int(max(0, seconds))
        let h = s / 3600
        let m = (s % 3600) / 60
        let sec = s % 60
        if h > 0 { return String(format: "%02d:%02d:%02d", h, m, sec) }
        return String(format: "%02d:%02d", m, sec)
    }
}
