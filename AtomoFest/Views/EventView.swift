import SwiftUI

struct EventView: View {
    @State private var info: EventInfo?
    @State private var announcements: [EventAnnouncement] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    private let moderation = ModerationService()

    var body: some View {
        NavigationStack {
            List {
                if let info {
                    Section("Información del evento") {
                        if let name = info.name { Label(name, systemImage: "sparkles") }
                        if let date = info.date { Label(date, systemImage: "calendar") }
                        if let time = info.time { Label(time, systemImage: "clock") }
                        if let loc  = info.location { Label(loc, systemImage: "mappin.and.ellipse") }
                        if let dress = info.dressCode { Label(dress, systemImage: "tshirt.fill") }
                        if let desc = info.description {
                            Text(desc).font(.callout).foregroundStyle(.secondary)
                        }
                    }
                }
                Section("Anuncios") {
                    if isLoading {
                        ProgressView()
                    } else if announcements.isEmpty {
                        Text("Aún no hay anuncios.").foregroundStyle(.secondary)
                    } else {
                        ForEach(announcements) { ann in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(ann.title).font(.headline)
                                Text(ann.message).font(.subheadline).foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                if let errorMessage {
                    Section { Text(errorMessage).foregroundStyle(.red) }
                }
            }
            .navigationTitle("Evento")
            .scrollContentBackground(.hidden)
            .background(LinearGradient.atomoNight.ignoresSafeArea())
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task { await load() }
            .refreshable { await load() }
        }
    }

    private func load() async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        info = try? await moderation.fetchEventInfo()
        announcements = (try? await moderation.fetchAnnouncements()) ?? []
    }
}
