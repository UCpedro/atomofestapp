import SwiftUI

struct PartyHubView: View {
    let currentUserId: UUID
    @State private var isAdmin: Bool = false
    private let profileService = ProfileService()

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.atomoNight.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        EnergyMeterView(compact: true)
                            .padding(.horizontal)

                        Text("Vive el Átomo Fest")
                            .font(.title2.weight(.heavy))
                            .foregroundStyle(LinearGradient.atomoBrand)
                            .padding(.horizontal)

                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(allTiles, id: \.title) { tile in
                                NavigationLink {
                                    tile.destination
                                } label: {
                                    HubTile(symbol: tile.symbol, title: tile.title, subtitle: tile.subtitle)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 40)
                    }
                    .padding(.top, 10)
                }
            }
            .navigationTitle("Fiesta")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task { await loadAdmin() }
        }
    }

    private struct Tile {
        let title: String
        let subtitle: String
        let symbol: String
        let destination: AnyView
    }

    private var allTiles: [Tile] {
        [
            Tile(title: "Check-in", subtitle: "Marca tu llegada",
                 symbol: "door.right.hand.open",
                 destination: AnyView(CheckInView(currentUserId: currentUserId))),
            Tile(title: "Votaciones", subtitle: "Decide en vivo",
                 symbol: "checkmark.seal",
                 destination: AnyView(PollsView(currentUserId: currentUserId, isAdmin: isAdmin))),
            Tile(title: "Encuestas", subtitle: "Pregunta del momento",
                 symbol: "bubble.left.and.bubble.right",
                 destination: AnyView(QuickSurveysView(currentUserId: currentUserId, isAdmin: isAdmin))),
            Tile(title: "Pide canción", subtitle: "Pídele al DJ",
                 symbol: "music.note",
                 destination: AnyView(SongRequestsView(currentUserId: currentUserId, isAdmin: isAdmin))),
            Tile(title: "Retos", subtitle: "Suma puntos",
                 symbol: "rosette",
                 destination: AnyView(ChallengesView(currentUserId: currentUserId))),
            Tile(title: "Ranking", subtitle: "Mira quién manda",
                 symbol: "trophy.fill",
                 destination: AnyView(LeaderboardView())),
            Tile(title: "Mapa", subtitle: "Conoce las zonas",
                 symbol: "map.fill",
                 destination: AnyView(PartyMapView())),
            Tile(title: "Foto grupal", subtitle: "Cuenta regresiva",
                 symbol: "person.3.fill",
                 destination: AnyView(GroupPhotoView(isAdmin: isAdmin))),
            Tile(title: "Ruleta Átomo", subtitle: "Tu giro de suerte",
                 symbol: "atom",
                 destination: AnyView(AtomRouletteView(currentUserId: currentUserId))),
            Tile(title: "Termómetro", subtitle: "Energía del evento",
                 symbol: "thermometer",
                 destination: AnyView(EnergyMeterFullView())),
            Tile(title: "Frase de la noche", subtitle: "Comparte y vota",
                 symbol: "quote.bubble.fill",
                 destination: AnyView(NightPhraseView(currentUserId: currentUserId))),
            Tile(title: "Cápsula del tiempo", subtitle: "Para mañana al 12",
                 symbol: "hourglass",
                 destination: AnyView(TimeCapsuleView(currentUserId: currentUserId))),
            Tile(title: "Bingo", subtitle: "Post-fiesta",
                 symbol: "square.grid.3x3.fill",
                 destination: AnyView(BingoView(currentUserId: currentUserId))),
            Tile(title: "Aftermovie", subtitle: "El recap",
                 symbol: "film.fill",
                 destination: AnyView(AftermovieView(currentUserId: currentUserId, mode: .aftermovie))),
            Tile(title: "No me acuerdo", subtitle: "Tu memoria personal",
                 symbol: "questionmark.bubble.fill",
                 destination: AnyView(AftermovieView(currentUserId: currentUserId, mode: .noMeAcuerdo))),
            Tile(title: "Cupones", subtitle: "Tu beneficio",
                 symbol: "ticket.fill",
                 destination: AnyView(CouponsView(currentUserId: currentUserId))),
            Tile(title: "Evento", subtitle: "Info y anuncios",
                 symbol: "calendar.badge.clock",
                 destination: AnyView(EventView()))
        ]
    }

    private func loadAdmin() async {
        if let profile = try? await profileService.fetchOrCreateMyProfile() {
            isAdmin = profile.isAdmin
        }
    }
}

private struct HubTile: View {
    let symbol: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                Circle().fill(LinearGradient.atomoBrand).frame(width: 44, height: 44)
                Image(systemName: symbol)
                    .foregroundStyle(.white)
                    .font(.system(size: 20, weight: .semibold))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.heavy)).foregroundStyle(Color.atomoText)
                Text(subtitle).font(.caption2).foregroundStyle(Color.atomoTextDim)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
        .padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.atomoPurple.opacity(0.25)))
    }
}
