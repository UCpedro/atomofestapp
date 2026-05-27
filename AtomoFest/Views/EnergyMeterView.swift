import SwiftUI

struct EnergyMeterView: View {
    @StateObject var vm: EnergyMeterViewModel
    var compact: Bool = false

    @MainActor
    init(vm: EnergyMeterViewModel? = nil, compact: Bool = false) {
        _vm = StateObject(wrappedValue: vm ?? EnergyMeterViewModel())
        self.compact = compact
    }

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 8 : 14) {
            HStack {
                Image(systemName: vm.milestone.symbol)
                    .foregroundStyle(LinearGradient.atomoBrand)
                Text("Energía Átomo")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Color.atomoText)
                Spacer()
                Text("\(vm.energyScore)%")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(LinearGradient.atomoBrand)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.atomoElevated)
                    RoundedRectangle(cornerRadius: 8)
                        .fill(LinearGradient.atomoBrand)
                        .frame(width: geo.size.width * CGFloat(vm.energyScore) / 100.0)
                        .animation(.easeInOut(duration: 0.5), value: vm.energyScore)
                }
            }
            .frame(height: 14)

            Text(vm.milestone.label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.atomoTextDim)

            if !compact {
                HStack(spacing: 10) {
                    pill(symbol: "photo", text: "\(vm.summary.totalPhotos)")
                    pill(symbol: "heart.fill", text: "\(vm.summary.totalReactions)")
                    pill(symbol: "checkmark.seal", text: "\(vm.summary.totalVotes)")
                    pill(symbol: "music.note", text: "\(vm.summary.totalSongRequests)")
                    pill(symbol: "rosette", text: "\(vm.summary.totalCompletedChallenges)")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(compact ? 14 : 18)
        .background(
            RoundedRectangle(cornerRadius: 18).fill(Color.atomoCard)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18).stroke(Color.atomoPurple.opacity(0.3))
        )
        .task { await vm.load() }
    }

    private func pill(symbol: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: symbol).font(.caption2)
            Text(text).font(.caption2.weight(.semibold))
        }
        .padding(.horizontal, 8).padding(.vertical, 4)
        .background(Color.atomoElevated, in: .capsule)
        .foregroundStyle(Color.atomoText)
    }
}

/// Pantalla dedicada del termómetro con detalle por métrica.
struct EnergyMeterFullView: View {
    @StateObject private var vm = EnergyMeterViewModel()

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 18) {
                    EnergyMeterView(vm: vm, compact: false).padding(.horizontal)
                    VStack(spacing: 12) {
                        ForEach(EnergyMilestone.allCases, id: \.self) { m in
                            HStack {
                                Image(systemName: m.symbol)
                                    .foregroundStyle(vm.energyScore >= m.threshold ? Color.atomoPurple : Color.atomoTextDim)
                                Text(m.label)
                                    .foregroundStyle(Color.atomoText)
                                Spacer()
                                Text("\(m.threshold)%").foregroundStyle(Color.atomoTextDim).font(.caption)
                            }
                            .padding()
                            .background(Color.atomoCard, in: .rect(cornerRadius: 12))
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
        }
        .navigationTitle("Termómetro")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task { await vm.load() }
        .refreshable { await vm.load() }
    }
}
