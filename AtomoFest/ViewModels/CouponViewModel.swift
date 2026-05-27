import Foundation

@MainActor
final class CouponViewModel: ObservableObject {
    @Published var coupons: [Coupon] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    private let service = CouponService()

    var available: [Coupon] { coupons.filter { !$0.isRedeemed } }
    var redeemed:  [Coupon] { coupons.filter {  $0.isRedeemed } }

    func load(userId: UUID) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            coupons = try await service.seedInitialCouponsIfNeeded(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func redeem(_ coupon: Coupon) async {
        do {
            try await service.redeem(coupon: coupon)
            if let idx = coupons.firstIndex(where: { $0.id == coupon.id }) {
                coupons[idx].isRedeemed = true
                coupons[idx].redeemedAt = Date()
            }
            successMessage = "Cupón canjeado: \(coupon.title)"
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
