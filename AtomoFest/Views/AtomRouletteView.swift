import SwiftUI

struct AtomRouletteView: View {
    let currentUserId: UUID
    @State private var existingSpin: RouletteSpin?
    @State private var lastResult: RouletteResult?
    @State private var isSpinning = false
    @State private var angle: Double = 0
    @State private var errorMessage: String?

    private let service = EventExperienceService()

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            VStack(spacing: 24) {
                wheel
                    .frame(width: 240, height: 240)
                    .padding(.top, 30)
                if let spin = existingSpin {
                    resultCard(result: spin.result, points: spin.pointsAwarded, isNew: false)
                } else if let result = lastResult {
                    resultCard(result: result.result, points: result.pointsAwarded, isNew: true)
                }
                Button {
                    Task { await spin() }
                } label: {
                    HStack {
                        if isSpinning { ProgressView().tint(.white) }
                        Text("GIRAR").bold().tracking(3)
                    }
                    .frame(maxWidth: .infinity).padding()
                    .background(LinearGradient.atomoBrand, in: .rect(cornerRadius: 14))
                    .foregroundStyle(.white)
                }
                .padding(.horizontal)
                .disabled(existingSpin != nil || isSpinning)
                .opacity(existingSpin != nil ? 0.5 : 1)

                if existingSpin != nil {
                    Text("Solo un giro por usuario. ¡Ya tienes el tuyo!")
                        .font(.caption).foregroundStyle(Color.atomoTextDim)
                }
                if let errorMessage {
                    Text(errorMessage).font(.footnote).foregroundStyle(Color.atomoRed)
                }
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Ruleta Átomo")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task { await load() }
    }

    private var wheel: some View {
        ZStack {
            Circle()
                .fill(LinearGradient.atomoBrand)
                .shadow(color: .atomoPurple.opacity(0.7), radius: 20)
            ForEach(0..<8, id: \.self) { i in
                Rectangle()
                    .fill(.white.opacity(0.15))
                    .frame(width: 2, height: 240)
                    .rotationEffect(.degrees(Double(i) * 22.5))
            }
            Circle().fill(Color.atomoBlack).frame(width: 60, height: 60)
            Image(systemName: "atom")
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(.white)
            // Indicador
            Image(systemName: "triangle.fill")
                .foregroundStyle(.white)
                .rotationEffect(.degrees(180))
                .offset(y: -130)
        }
        .rotationEffect(.degrees(angle))
        .animation(.easeOut(duration: 2.2), value: angle)
    }

    private func resultCard(result: String, points: Int, isNew: Bool) -> some View {
        VStack(spacing: 6) {
            Text(isNew ? "¡GANASTE!" : "Tu resultado")
                .font(.caption.weight(.heavy)).tracking(2)
                .foregroundStyle(Color.atomoPink)
            Text(result)
                .font(.title2.weight(.bold))
                .foregroundStyle(Color.atomoText)
            if points > 0 {
                Text("+\(points) puntos")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(LinearGradient.atomoBrand)
            }
        }
        .frame(maxWidth: .infinity).padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.atomoPurple.opacity(0.4)))
    }

    private func load() async {
        guard SupabaseConfig.isConfigured else { return }
        existingSpin = try? await service.mySpin(userId: currentUserId)
    }

    private func spin() async {
        guard !isSpinning else { return }
        isSpinning = true
        angle += Double.random(in: 720...1440)
        do {
            try await Task.sleep(nanoseconds: 1_400_000_000)
            let result = try await service.spin()
            lastResult = result
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
        isSpinning = false
    }
}
