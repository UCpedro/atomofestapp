import SwiftUI

struct BingoView: View {
    let currentUserId: UUID
    @StateObject private var vm = BingoViewModel()

    private let columns = [GridItem(.adaptive(minimum: 100), spacing: 8)]

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 14) {
                    header
                    if vm.isLoading && vm.tiles.isEmpty {
                        ProgressView().tint(.atomoPurple).padding()
                    } else {
                        LazyVGrid(columns: columns, spacing: 8) {
                            ForEach(vm.tiles) { tile in
                                BingoCard(text: tile.text,
                                          isChecked: vm.isChecked(tile)) {
                                    Task { await vm.toggle(tile, userId: currentUserId) }
                                }
                            }
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Bingo")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task { await vm.load(userId: currentUserId) }
        .refreshable { await vm.load(userId: currentUserId) }
    }

    private var header: some View {
        VStack(spacing: 4) {
            Text("Bingo post-fiesta")
                .font(.title2.weight(.heavy)).foregroundStyle(LinearGradient.atomoBrand)
            Text("Marca todo lo que pasó. \(vm.checkedCount)/\(vm.tiles.count)")
                .font(.caption).foregroundStyle(Color.atomoTextDim)
            if vm.hasFullCard {
                Label("¡Cartón completo!", systemImage: "star.fill")
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(LinearGradient.atomoBrand, in: .capsule)
                    .foregroundStyle(.white)
            }
        }
    }
}

private struct BingoCard: View {
    let text: String
    let isChecked: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(isChecked ? AnyShapeStyle(LinearGradient.atomoBrand) : AnyShapeStyle(Color.atomoCard))
                if isChecked {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.white.opacity(0.6))
                }
                Text(text)
                    .font(.caption.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(isChecked ? .white : Color.atomoText)
                    .padding(8)
            }
            .frame(height: 100)
            .overlay(
                RoundedRectangle(cornerRadius: 12).stroke(Color.atomoPurple.opacity(isChecked ? 0.6 : 0.25))
            )
        }
        .buttonStyle(.plain)
    }
}
