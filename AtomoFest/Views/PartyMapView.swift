import SwiftUI

struct PartyMapView: View {
    @State private var zones: [EventZone] = []
    @State private var selected: EventZone?
    @State private var isHere: EventZone?
    @State private var isLoading = false
    private let service = EventExperienceService()

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            VStack(spacing: 0) {
                mapCanvas
                if let zone = selected { detailCard(zone) }
            }
        }
        .navigationTitle("Mapa")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task { await load() }
        .refreshable { await load() }
    }

    private var mapCanvas: some View {
        GeometryReader { geo in
            ZStack {
                // Fondo del plano
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.atomoCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(LinearGradient.atomoBrand, lineWidth: 1.5)
                    )
                    .overlay(
                        // Grilla decorativa
                        Path { path in
                            let step: CGFloat = 50
                            for x in stride(from: 0, to: geo.size.width, by: step) {
                                path.move(to: CGPoint(x: x, y: 0))
                                path.addLine(to: CGPoint(x: x, y: geo.size.height))
                            }
                            for y in stride(from: 0, to: geo.size.height, by: step) {
                                path.move(to: CGPoint(x: 0, y: y))
                                path.addLine(to: CGPoint(x: geo.size.width, y: y))
                            }
                        }.stroke(Color.atomoPurple.opacity(0.08), lineWidth: 1)
                    )

                ForEach(zones) { zone in
                    zoneBubble(zone: zone, in: geo.size)
                }
            }
            .padding(8)
        }
        .padding()
    }

    private func zoneBubble(zone: EventZone, in size: CGSize) -> some View {
        let x = CGFloat(zone.positionX ?? 0.5) * size.width
        let y = CGFloat(zone.positionY ?? 0.5) * size.height
        let isCurrent = isHere?.id == zone.id

        return VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(LinearGradient.atomoBrand)
                    .frame(width: 48, height: 48)
                    .shadow(color: .atomoPurple.opacity(0.6), radius: isCurrent ? 16 : 6)
                Image(systemName: zone.icon ?? "mappin")
                    .foregroundStyle(.white)
                if isCurrent {
                    Circle()
                        .stroke(Color.atomoBlue, lineWidth: 3)
                        .frame(width: 60, height: 60)
                }
            }
            Text(zone.name)
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.atomoText)
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background(Color.atomoElevated.opacity(0.85), in: .capsule)
        }
        .position(x: x, y: y)
        .onTapGesture {
            selected = zone
        }
    }

    private func detailCard(_ zone: EventZone) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: zone.icon ?? "mappin")
                    .foregroundStyle(LinearGradient.atomoBrand)
                Text(zone.name)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.atomoText)
                Spacer()
                Button { selected = nil } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(Color.atomoTextDim)
                }
            }
            if let desc = zone.description {
                Text(desc).foregroundStyle(Color.atomoTextDim)
            }
            Button {
                isHere = (isHere?.id == zone.id) ? nil : zone
            } label: {
                Label(isHere?.id == zone.id ? "Estás aquí" : "Estoy aquí",
                      systemImage: "location.fill")
                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                    .background(LinearGradient.atomoBrand, in: .rect(cornerRadius: 12))
                    .foregroundStyle(.white)
            }
        }
        .padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.atomoPurple.opacity(0.3)))
        .padding()
    }

    private func load() async {
        guard SupabaseConfig.isConfigured else { return }
        isLoading = true
        defer { isLoading = false }
        zones = (try? await service.fetchZones()) ?? []
    }
}
