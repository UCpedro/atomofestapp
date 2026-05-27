import SwiftUI

struct CouponsView: View {
    let currentUserId: UUID
    @StateObject private var vm = CouponViewModel()
    @State private var toRedeem: Coupon?

    var body: some View {
        NavigationStack {
            List {
                if vm.isLoading && vm.coupons.isEmpty {
                    ProgressView()
                } else {
                    if !vm.available.isEmpty {
                        Section("Disponibles") {
                            ForEach(vm.available) { coupon in
                                CouponRow(coupon: coupon, isRedeemed: false)
                                    .contentShape(.rect)
                                    .onTapGesture { toRedeem = coupon }
                            }
                        }
                    }
                    if !vm.redeemed.isEmpty {
                        Section("Canjeados") {
                            ForEach(vm.redeemed) { coupon in
                                CouponRow(coupon: coupon, isRedeemed: true)
                            }
                        }
                    }
                    if vm.coupons.isEmpty {
                        EmptyStateView(
                            symbol: "ticket",
                            title: "Aún sin cupones",
                            subtitle: "Pronto se asignarán tus cupones."
                        )
                    }
                }
            }
            .navigationTitle("Cupones")
            .scrollContentBackground(.hidden)
            .background(LinearGradient.atomoNight.ignoresSafeArea())
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task { await vm.load(userId: currentUserId) }
            .refreshable { await vm.load(userId: currentUserId) }
            .alert("¿Canjear cupón?", isPresented: Binding(
                get: { toRedeem != nil },
                set: { if !$0 { toRedeem = nil } }
            )) {
                Button("Cancelar", role: .cancel) { toRedeem = nil }
                Button("Canjear") {
                    if let coupon = toRedeem {
                        Task { await vm.redeem(coupon); toRedeem = nil }
                    }
                }
            } message: {
                Text("Se marcará como usado. Esta acción no se puede deshacer.")
            }
            .alert("Error", isPresented: Binding(
                get: { vm.errorMessage != nil },
                set: { if !$0 { vm.errorMessage = nil } }
            )) {
                Button("OK") { vm.errorMessage = nil }
            } message: {
                Text(vm.errorMessage ?? "")
            }
        }
    }
}

private struct CouponRow: View {
    let coupon: Coupon
    let isRedeemed: Bool

    var body: some View {
        HStack {
            Image(systemName: isRedeemed ? "checkmark.seal.fill" : "ticket.fill")
                .font(.title)
                .foregroundStyle(isRedeemed ? Color.atomoBlue : Color.atomoPurple)
            VStack(alignment: .leading) {
                Text(coupon.title).font(.headline).foregroundStyle(Color.atomoText)
                Text(coupon.code)
                    .font(.system(.subheadline, design: .monospaced))
                    .foregroundStyle(Color.atomoTextDim)
            }
            Spacer()
            if isRedeemed {
                Text("Usado").font(.caption).foregroundStyle(Color.atomoTextDim)
            } else {
                Image(systemName: "chevron.right").foregroundStyle(Color.atomoPink)
            }
        }
        .padding(.vertical, 4)
        .opacity(isRedeemed ? 0.6 : 1)
        .listRowBackground(Color.atomoCard)
    }
}
