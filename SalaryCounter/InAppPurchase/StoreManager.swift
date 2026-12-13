import StoreKit
import SwiftUI
import WidgetKit

class StoreManager: ObservableObject {
    @Published var products: [Product] = []  // Holds available products
    @Published var hasPremiumAccess: Bool = false
    @Published var purchaseError: String?
    @Published var isLoading: Bool = false   // Indicates loading state
    @Published var restoreMessage: String?

    init() {
        // Load stored premium access status
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        self.hasPremiumAccess = defaults?.bool(forKey: "hasPremiumAccess") ?? false

        // Fetch products on init
        fetchProducts()

        // Start listening for transaction updates
        listenForTransactionUpdates()

        // Check entitlements (catches offer codes redeemed outside the app)
        checkCurrentEntitlements()
    }


    // Fetch available products
    func fetchProducts() {
        Task {
            DispatchQueue.main.async {
                self.isLoading = true  // Start loading
            }
            do {
                let storeProducts = try await Product.products(for: ["com.jeongpei.motivcount.motivcountplus"])
                DispatchQueue.main.async {
                    self.products = storeProducts
                    self.isLoading = false  // End loading
                }
            } catch {
                DispatchQueue.main.async {
                    print("Failed to load products: \(error)")
                    self.isLoading = false  // End loading on error
                }
            }
        }
    }

    // Initiate a purchase
    func purchaseProduct(_ product: Product) {
        Task {
            DispatchQueue.main.async {
                self.isLoading = true  // Start loading
            }
            do {
                let result = try await product.purchase()
                
                switch result {
                case .success(let verification):
                    if case .verified(let transaction) = verification {
                        DispatchQueue.main.async {
                            self.hasPremiumAccess = true
                            let defaults = UserDefaults(suiteName: "group.salarycounter")
                            defaults?.set(true, forKey: "hasPremiumAccess")
                            WidgetCenter.shared.reloadAllTimelines()  // Refresh widget after purchase
                            self.isLoading = false  // End loading
                        }
                        await transaction.finish()
                    } else {
                        DispatchQueue.main.async {
                            self.isLoading = false  // End loading if verification fails
                        }
                        print("Purchase failed verification.")
                    }
                    
                case .userCancelled:
                    DispatchQueue.main.async {
                        self.isLoading = false  // End loading on cancel
                    }
                    print("User cancelled the purchase.")
                    
                case .pending:
                    DispatchQueue.main.async {
                        self.isLoading = false  // End loading on pending state
                    }
                    print("Purchase is pending.")
                @unknown default:
                    fatalError()
                }
            } catch {
                DispatchQueue.main.async {
                    self.purchaseError = error.localizedDescription
                    self.isLoading = false  // End loading on error
                }
                print("Purchase failed: \(error.localizedDescription)")
            }
        }
    }

    // Restore purchases
    func restorePurchases() {
        Task {
            DispatchQueue.main.async {
                self.isLoading = true  // Start loading
            }
            do {
                try await AppStore.sync()
                var restored = false
                for await result in Transaction.currentEntitlements {
                    if case .verified(let transaction) = result,
                       transaction.productID == "com.jeongpei.motivcount.motivcountplus",
                       transaction.revocationDate == nil {
                        restored = true
                    }
                }
                await MainActor.run {
                    if restored {
                        self.hasPremiumAccess = true
                        let defaults = UserDefaults(suiteName: "group.salarycounter")
                        defaults?.set(true, forKey: "hasPremiumAccess")
                        WidgetCenter.shared.reloadAllTimelines()
                        print("Purchase restored!")
                    } else {
                        self.restoreMessage = NSLocalizedString("No purchases to restore", comment: "")
                    }
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.purchaseError = error.localizedDescription
                    self.isLoading = false
                }
                print("Failed to restore purchases: \(error)")
            }
        }
    }

    // Listen for transaction updates (includes offer codes redeemed outside the app)
    func listenForTransactionUpdates() {
        Task {
            print("[StoreManager] Transaction.updates listener started")
            for await transaction in Transaction.updates {
                print("[StoreManager] Transaction.updates received: \(transaction)")
                if case .verified(let verifiedTransaction) = transaction {
                    print("[StoreManager] Verified transaction for: \(verifiedTransaction.productID)")
                    if verifiedTransaction.productID == "com.jeongpei.motivcount.motivcountplus" {
                        if verifiedTransaction.revocationDate != nil {
                            // Transaction was revoked (refund/chargeback)
                            await MainActor.run {
                                self.hasPremiumAccess = false
                                let defaults = UserDefaults(suiteName: "group.salarycounter")
                                defaults?.set(false, forKey: "hasPremiumAccess")
                                WidgetCenter.shared.reloadAllTimelines()
                                print("[StoreManager] Transaction revoked, premium access removed.")
                            }
                        } else {
                            await MainActor.run {
                                self.hasPremiumAccess = true
                                let defaults = UserDefaults(suiteName: "group.salarycounter")
                                defaults?.set(true, forKey: "hasPremiumAccess")
                                WidgetCenter.shared.reloadAllTimelines()
                                print("[StoreManager] Transaction updated, premium access granted.")
                            }
                        }
                        await verifiedTransaction.finish()
                    }
                }
            }
        }
    }

    // Check current entitlements (catches offer codes redeemed while app was closed)
    func checkCurrentEntitlements() {
        Task {
            print("[StoreManager] Checking current entitlements...")
            var found = false
            for await result in Transaction.currentEntitlements {
                print("[StoreManager] Entitlement found: \(result)")
                if case .verified(let transaction) = result,
                   transaction.productID == "com.jeongpei.motivcount.motivcountplus",
                   transaction.revocationDate == nil {
                    found = true
                }
            }
            await MainActor.run {
                let defaults = UserDefaults(suiteName: "group.salarycounter")
                if found && !self.hasPremiumAccess {
                    self.hasPremiumAccess = true
                    defaults?.set(true, forKey: "hasPremiumAccess")
                    WidgetCenter.shared.reloadAllTimelines()
                    print("[StoreManager] Entitlement verified, premium access granted.")
                } else if !found && self.hasPremiumAccess {
                    self.hasPremiumAccess = false
                    defaults?.set(false, forKey: "hasPremiumAccess")
                    WidgetCenter.shared.reloadAllTimelines()
                    print("[StoreManager] No valid entitlement found, premium access revoked.")
                } else if !found {
                    print("[StoreManager] No entitlements found for motivcountplus")
                }
            }
        }
    }
}
