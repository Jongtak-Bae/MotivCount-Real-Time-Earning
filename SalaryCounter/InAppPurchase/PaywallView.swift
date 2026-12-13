import SwiftUI
import WidgetKit

struct PaywallView: View {
    @ObservedObject var storeManager: StoreManager
    @Environment(\.presentationMode) var presentationMode
    @Binding var showStorePayWall: Bool
    @AppStorage("hasPremiumAccess", store: UserDefaults(suiteName: "group.salarycounter")) var hasPremiumAccess: Bool = false
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    var isInSettings: Bool = false
 

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topTrailing) {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .center, spacing: 0) {
                        // Hero section with widget faces
                        GeometryReader { scrollGeometry in
                            ZStack {
                                Image("paywall-widget-faces")
                                    .resizable()
                                    .scaledToFill()
                                    
                                    .rotationEffect(.degrees(-30))
                                    .mask(
                                        LinearGradient(
                                            colors: [
                                                Color.black,
                                                Color.black,
                                                Color.black.opacity(0.8),
                                                Color.black.opacity(0.0)
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                            }
                            .frame(width: scrollGeometry.size.width)
                            .frame(height: 350 + geometry.safeAreaInsets.top)
                            .offset(y: -geometry.safeAreaInsets.top)
                        }
                        .frame(height: 350)

                        // Features section with glass effect - overlaps hero
                        VStack(alignment: .center, spacing: 20) {
                            // Title section
                            VStack(spacing: 8) {
                                HStack(spacing: 0) {
                                    Text(NSLocalizedString("Get MotivCount", comment: ""))
                                        .font(.system(size: 34, weight: .bold))
                                        .foregroundColor(.primary)
                                    Text("+")
                                        .font(.system(size: 34, weight: .bold))
                                        .foregroundColor(Color(hex: 0xFFA740))
                                }

                                Text(NSLocalizedString("Unlock all features", comment: ""))
                                    .font(.system(size: 17, weight: .regular))
                                    .foregroundColor(.secondary)
                            }
                            //.padding(.vertical, 24)

                            Divider()

                            // Include label
                            Text(NSLocalizedString("Include", comment: ""))
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            FeatureRow(icon: "checkmark.seal", text: "Enjoy all widget faces")
                            FeatureRow(icon: "checkmark.seal", text: "Lock screen widgets")
                            FeatureRow(icon: "checkmark.seal", text: "Exclusive app icons")
                            FeatureRow(icon: "checkmark.seal", text: "Get all future premium updates")
                        }
                        .padding(24)
                        .frame(maxWidth: .infinity)
                        .background(
                            Group {
                                if #available(iOS 26.0, *) {
                                    RoundedRectangle(cornerRadius: 16)
                                        //.fill(.ultraThinMaterial)
//                                        .fill(.white)
                                        .glassEffect(.clear,in: RoundedRectangle(cornerRadius: 16))
                                } else {
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(.ultraThinMaterial)
                                }
                            }
                        )
                        .padding(.horizontal, 24)
                        .offset(y: -60)

                        Spacer()
                            .frame(height: 40)
                    }
                }
                //.background(Color(hex: 0xf9f9f9))
                
                .ignoresSafeArea(edges: .top)
                

                // Footer and CTA pinned to bottom
                VStack(spacing: 16) {
                    // Footer with links
                    HStack(spacing: 16) {
                        Link(destination: URL(string: "https://sites.google.com/view/motivcountprivacypolicy/home")!) {
                            Text(NSLocalizedString("Privacy", comment: ""))
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Button(action: {
                            storeManager.restorePurchases()
                        }) {
                            Text(NSLocalizedString("Restore Purchase", comment: ""))
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Button(action: {
                            if let url = URL(string: "https://apps.apple.com/redeem?ctx=offercodes&id=6670250582") {
                                openURL(url)
                            }
                        }) {
                            Text(NSLocalizedString("Redeem Code", comment: ""))
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Link(destination: getLocalizedAppleLegalURL(path: "legal/internet-services/itunes/dev/stdeula/")) {
                            Text(NSLocalizedString("Terms", comment: ""))
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical)

                    // Purchase button
                    if storeManager.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.black)
                            .cornerRadius(16)
                            .padding(.horizontal, 24)
                    } else if let product = storeManager.products.first {
                        Button(action: {
                            storeManager.purchaseProduct(product)
                        }) {
                            Text("\(product.displayPrice) \(NSLocalizedString("One Time Purchase", comment: ""))")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(Color("White"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 17)
                                .background(Color("Primary"))
                                .cornerRadius(16)
                        }
                        .padding(.horizontal, 24)
                    } else {
                        Text(NSLocalizedString("Loading product info...", comment: ""))
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.bottom, 24)
                .background(Color(UIColor.systemBackground))
                .shadow(color: .black.opacity(0.25), radius: 5, x: 0, y: 6)
              


            }

                // Close button overlaying the hero image
                Button {
                    showStorePayWall = false
                } label: {
                    Image(systemName: "xmark")
                        .foregroundColor(Color("Primary"))
                }
                .padding(.top, geometry.safeAreaInsets.top + 12)
                .padding(.trailing, 20)
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .background(Color(UIColor.systemBackground))
        .onAppear {
            storeManager.fetchProducts()
        }
        .onChange(of: storeManager.hasPremiumAccess) {
            if storeManager.hasPremiumAccess {
                showStorePayWall = false
            }
        }
        .onChange(of: scenePhase) {
            if scenePhase == .active {
                // Re-check entitlements when returning from App Store redeem flow
                storeManager.checkCurrentEntitlements()
            }
        }
        .alert(storeManager.restoreMessage ?? "", isPresented: Binding(
            get: { storeManager.restoreMessage != nil },
            set: { if !$0 { storeManager.restoreMessage = nil } }
        )) {
            Button(NSLocalizedString("OK", comment: ""), role: .cancel) {}
        }
    }
}




// MARK: - Supporting Views
struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .regular))
                .foregroundColor(.primary)
                .frame(width: 20, alignment: .center)

            Text(NSLocalizedString(text, comment: ""))
                .font(.system(size: 17, weight: .regular))
                .foregroundColor(.primary)

            Spacer()
        }
    }
}

// MARK: - Preference Key
struct HeroHeightPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Preview
#Preview {
    Group{

        PaywallView(storeManager: StoreManager(), showStorePayWall: .constant(true))
            .preferredColorScheme(.dark)
    }

}
