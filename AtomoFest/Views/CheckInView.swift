import SwiftUI

struct CheckInView: View {
    let currentUserId: UUID
    @State private var myCheckIn: CheckIn?
    @State private var total: Int = 0
    @State private var isLoading = false
    @State private var isPosting = false
    @State private var errorMessage: String?
    @State private var isAdmin = false

    private let service = CheckInService()
    private let profileService = ProfileService()

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            VStack(spacing: 22) {
                Image(systemName: myCheckIn == nil ? "door.right.hand.open" : "checkmark.seal.fill")
                    .font(.system(size: 90))
                    .foregroundStyle(LinearGradient.atomoBrand)

                if let ci = myCheckIn {
                    Text("¡Ya llegaste!")
                        .font(.title.weight(.heavy))
                        .foregroundStyle(Color.atomoText)
                    Text("Check-in realizado a las \(Self.timeFormatter.string(from: ci.checkedInAt))")
                        .foregroundStyle(Color.atomoTextDim)
                } else {
                    Text("¿Ya llegaste al Átomo Fest?")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(Color.atomoText)
                    Button {
                        Task { await doCheckIn() }
                    } label: {
                        HStack {
                            if isPosting { ProgressView().tint(.white) }
                            Text("YA LLEGUÉ").bold().tracking(2)
                        }
                        .frame(maxWidth: .infinity).padding()
                        .background(LinearGradient.atomoBrand, in: .rect(cornerRadius: 14))
                        .foregroundStyle(.white)
                    }
                    .disabled(isPosting)
                }

                if isAdmin {
                    Text("Check-ins totales: \(total)")
                        .font(.footnote)
                        .foregroundStyle(Color.atomoTextDim)
                        .padding(.top, 12)
                }

                if let errorMessage {
                    Text(errorMessage).font(.footnote).foregroundStyle(Color.atomoRed)
                }
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Check-in")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task { await load() }
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        myCheckIn = try? await service.myCheckIn(userId: currentUserId)
        if let profile = try? await profileService.fetchOrCreateMyProfile() {
            isAdmin = profile.isAdmin
            if profile.isAdmin {
                total = (try? await service.totalCheckIns()) ?? 0
            }
        }
    }

    private func doCheckIn() async {
        isPosting = true
        defer { isPosting = false }
        do {
            myCheckIn = try await service.checkIn(userId: currentUserId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f
    }()
}
