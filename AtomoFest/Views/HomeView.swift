import SwiftUI

struct HomeView: View {
    let currentUserId: UUID
    @EnvironmentObject var features: AppFeatures

    @State private var announcements: [EventAnnouncement] = []
    @State private var topSong: SongRequestAggregate?
    @State private var topPoll: PollAggregate?
    @State private var topChallenge: Challenge?
    @State private var groupPhoto: EventScheduleItem?
    @State private var myCheckIn: CheckIn?
    @State private var now = Date()
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let moderation  = ModerationService()
    private let songs       = SongRequestService()
    private let polls       = PollService()
    private let challenges  = ChallengeService()
    private let experience  = EventExperienceService()
    private let checkIn     = CheckInService()
    private let timer       = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.atomoNight.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 18) {
                        welcomeCard
                        if features.partyEnabled {
                            EnergyMeterView(compact: true)
                            if let myCheckIn { checkInBanner(myCheckIn) } else { checkInPrompt }
                            if let groupPhoto, let date = groupPhoto.scheduledAt { groupPhotoBanner(date: date) }
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    if let topSong { topSongCard(topSong) }
                                    if let topPoll { topPollCard(topPoll) }
                                    if let topChallenge { topChallengeCard(topChallenge) }
                                }
                            }
                        }
                        announcementsSection
                        if let errorMessage {
                            Text(errorMessage).font(.footnote).foregroundStyle(Color.atomoRed)
                        }
                    }
                    .padding()
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Inicio")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task { await load() }
            .refreshable { await load() }
            .onReceive(timer) { _ in now = Date() }
        }
    }

    private var welcomeCard: some View {
        VStack(spacing: 12) {
            Image("AtomoLogo")
                .resizable().scaledToFit()
                .frame(width: 120, height: 120)
                .clipShape(.rect(cornerRadius: 22))
                .shadow(color: .atomoPurple.opacity(0.6), radius: 18, y: 6)
            Text("Bienvenido al Átomo Fest")
                .font(.system(size: 26, weight: .heavy, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundStyle(LinearGradient.atomoBrand)
            Text("Captura, vota, retos, ranking. La fiesta está en tu mano.")
                .font(.footnote).foregroundStyle(Color.atomoTextDim)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    private var checkInPrompt: some View {
        NavigationLink {
            CheckInView(currentUserId: currentUserId)
        } label: {
            HStack {
                Image(systemName: "door.right.hand.open")
                    .foregroundStyle(LinearGradient.atomoBrand)
                VStack(alignment: .leading) {
                    Text("Marca tu llegada").font(.headline).foregroundStyle(Color.atomoText)
                    Text("Toca para hacer check-in").font(.caption).foregroundStyle(Color.atomoTextDim)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Color.atomoTextDim)
            }
            .padding()
            .background(Color.atomoCard, in: .rect(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.atomoPurple.opacity(0.3)))
        }
        .buttonStyle(.plain)
    }

    private func checkInBanner(_ ci: CheckIn) -> some View {
        HStack {
            Image(systemName: "checkmark.seal.fill").foregroundStyle(.green)
            Text("Check-in a las \(Self.timeF.string(from: ci.checkedInAt))")
                .foregroundStyle(Color.atomoText)
            Spacer()
        }
        .padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 14))
    }

    private func groupPhotoBanner(date: Date) -> some View {
        let diff = date.timeIntervalSince(now)
        return NavigationLink {
            GroupPhotoView(isAdmin: false)
        } label: {
            HStack {
                Image(systemName: "person.3.fill").foregroundStyle(LinearGradient.atomoBrand)
                VStack(alignment: .leading) {
                    Text("Foto grupal").font(.headline).foregroundStyle(Color.atomoText)
                    Text(diff > 0
                         ? "En \(Self.formatRelative(diff))"
                         : "Ya programada")
                        .font(.caption).foregroundStyle(Color.atomoTextDim)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Color.atomoTextDim)
            }
            .padding()
            .background(Color.atomoCard, in: .rect(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    private func topSongCard(_ song: SongRequestAggregate) -> some View {
        horizCard(symbol: "music.note", title: "Top canción", value: song.song.title, subtitle: "\(song.voteCount) votos")
    }

    private func topPollCard(_ poll: PollAggregate) -> some View {
        horizCard(symbol: "checkmark.seal", title: "Votación activa", value: poll.poll.question, subtitle: "\(poll.totalVotes) votos")
    }

    private func topChallengeCard(_ challenge: Challenge) -> some View {
        horizCard(symbol: "rosette", title: "Reto recomendado", value: challenge.title, subtitle: "+\(challenge.points) pts")
    }

    private func horizCard(symbol: String, title: String, value: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.atomoPink)
            Text(value).font(.headline).foregroundStyle(Color.atomoText).lineLimit(2)
            Text(subtitle).font(.caption2).foregroundStyle(Color.atomoTextDim)
        }
        .frame(width: 220, alignment: .leading)
        .padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.atomoPurple.opacity(0.3)))
    }

    private var announcementsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Anuncios", systemImage: "megaphone.fill")
                .font(.headline).foregroundStyle(Color.atomoText)
            if announcements.isEmpty {
                Text("Sin anuncios todavía.").foregroundStyle(Color.atomoTextDim).font(.subheadline)
            } else {
                ForEach(announcements) { ann in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(ann.title).font(.subheadline.weight(.bold)).foregroundStyle(Color.atomoText)
                        Text(ann.message).font(.footnote).foregroundStyle(Color.atomoTextDim)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.atomoCard, in: .rect(cornerRadius: 12))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func load() async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        async let _anns = moderation.fetchAnnouncements()
        async let _songs = songs.fetchAggregates(currentUserId: currentUserId)
        async let _polls = polls.fetchAggregates(category: "main", currentUserId: currentUserId)
        async let _challenges = challenges.fetchActive()
        async let _schedule = experience.fetchGroupPhotoSchedule()
        async let _checkIn = checkIn.myCheckIn(userId: currentUserId)

        announcements = (try? await _anns) ?? []
        topSong       = (try? await _songs)?.first
        topPoll       = (try? await _polls)?.first
        topChallenge  = (try? await _challenges)?.first
        groupPhoto    = try? await _schedule
        myCheckIn     = try? await _checkIn
    }

    private static let timeF: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "HH:mm"; return f
    }()

    private static func formatRelative(_ seconds: TimeInterval) -> String {
        let s = Int(max(0, seconds))
        let h = s / 3600; let m = (s % 3600) / 60
        if h > 0 { return "\(h)h \(m)m" }
        return "\(m)m"
    }
}
