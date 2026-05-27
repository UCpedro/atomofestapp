import Foundation
import Supabase

struct CouponService {
    private var client: SupabaseClient { SupabaseManager.shared.client }

    private struct CouponInsert: Encodable {
        let user_id: UUID
        let title: String
        let code: String
    }

    private struct RedeemPatch: Encodable {
        let is_redeemed: Bool
        let redeemed_at: Date
    }

    func fetchMyCoupons(userId: UUID) async throws -> [Coupon] {
        try await client
            .from("coupons")
            .select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: true)
            .execute()
            .value
    }

    /// Si el usuario aún no tiene cupones, le crea los 3 por defecto.
    func seedInitialCouponsIfNeeded(userId: UUID) async throws -> [Coupon] {
        let existing = try await fetchMyCoupons(userId: userId)
        if !existing.isEmpty { return existing }

        let payload = Coupon.defaultTitles.map {
            CouponInsert(user_id: userId, title: $0, code: Coupon.makeCode())
        }
        try await client.from("coupons").insert(payload).execute()
        return try await fetchMyCoupons(userId: userId)
    }

    func redeem(coupon: Coupon) async throws {
        try await client
            .from("coupons")
            .update(RedeemPatch(is_redeemed: true, redeemed_at: Date()))
            .eq("id", value: coupon.id)
            .execute()
    }
}
