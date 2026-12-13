import Foundation

// PromoCodeService - Firebase removed
// Promo codes are now handled through App Store Connect
class PromoCodeService {
    // Function to redeem promo code (disabled - use App Store promo codes instead)
    func redeemPromoCode(_ code: String, completion: @escaping (Result<Bool, Error>) -> Void) {
        // Firebase removed - promo code feature disabled
        // Use Apple's built-in App Store promo codes instead
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            completion(.failure(NSError(
                domain: "PromoCodeError",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "Promo code feature disabled. Please use App Store promo codes."]
            )))
        }
    }
}
