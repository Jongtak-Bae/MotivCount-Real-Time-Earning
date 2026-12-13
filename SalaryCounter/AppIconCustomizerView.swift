//
//  AppIconCustomizerView.swift
//  SalaryCounter
//
//  Created for custom app icon feature
//

import SwiftUI

struct AppIconCustomizerView: View {

    @StateObject private var iconManager = AppIconManager.shared
    @State private var selectedIcon: AppIcon
    @State private var showPaywall = false
    @State private var isChangingIcon = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.colorScheme) var colorScheme
    @AppStorage("hasPremiumAccess", store: UserDefaults(suiteName: "group.salarycounter")) var hasPremiumAccess: Bool = false

    // Explicit initializer to allow previews and callers to set an initial icon
    init(selectedIcon: AppIcon? = nil) {
        // Initialize the _selectedIcon State with a default of the current icon
        _selectedIcon = State(initialValue: selectedIcon ?? AppIconManager.shared.currentIcon)
    }

    var body: some View {
        ZStack {
           

            VStack(spacing: 0) {
                Spacer()

                // App icon preview centered
                iconPreview

                Spacer()

                // Symbol selection and button at bottom
                symbolSelectionWithButton
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .sheet(isPresented: $showPaywall) {
            PaywallView(storeManager: StoreManager(), showStorePayWall: $showPaywall)
        }
        .alert("Icon Change Failed", isPresented: $showErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Subviews

    private var iconPreview: some View {
        Image(selectedIcon.previewImageName)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 200, height: 200)
            .cornerRadius(42.857)
            .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 8)
    }

    private var symbolSelectionWithButton: some View {
        VStack(spacing: 0) {
            VStack(spacing: 44) {
                // "Choose Symbols" label
                Text("Choose Symbols")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(.secondary)
                    .tracking(-0.23)

                // Symbol grid
                symbolGrid

                // Change App Icon Button
                changeIconButton
            }
            .padding(.top, 24)
            .padding(.bottom, 48)
            .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity)
        .background(
            Group {
                if #available(iOS 26.0, *) {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.ultraThinMaterial)
                        .glassEffect(in: RoundedRectangle(cornerRadius: 20))
                } else {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.ultraThinMaterial)
                }
            }
            .ignoresSafeArea(edges: .bottom)
        )
    }

    private var symbolGrid: some View {
        let symbols: [AppIcon] = [.default, .icon1, .icon2, .icon3, .icon4, .icon5, .icon6, .icon7]

        return VStack(spacing: 24) {
            HStack(spacing: 48) {
                ForEach(symbols.prefix(4), id: \.self) { icon in
                    symbolButton(for: icon)
                }
            }

            HStack(spacing: 48) {
                ForEach(symbols.suffix(4), id: \.self) { icon in
                    symbolButton(for: icon)
                }
            }
        }
    }

    private func symbolButton(for icon: AppIcon) -> some View {
        let isSelected = selectedIcon == icon

        return ZStack {
            // Background circle
            Circle()
                .fill(Color("White"))
                .frame(width: 56, height: 56)
                .overlay(
                    Circle()
                        .strokeBorder(Color("Primary"), lineWidth: isSelected ? 4 : 0)
                )

            // Symbol image
            Image(icon.symbolImageName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 32, height: 32)
                .foregroundStyle(Color("Primary"))

        }
        .frame(width: 48, height: 48)
        .onTapGesture {
            handleSymbolTap(icon)
        }
    }

    private var changeIconButton: some View {
        let isCurrentIcon = selectedIcon == iconManager.currentIcon
        let buttonBackground = isCurrentIcon ? Color.gray : Color.black

        return Button(action: {
            changeIcon()
        }) {
            Text(NSLocalizedString("Change App Icon", comment: ""))
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .background(buttonBackground)
                .cornerRadius(16)
        }
        .disabled(isCurrentIcon || isChangingIcon)
        .opacity(isCurrentIcon || isChangingIcon ? 0.6 : 1.0)
    }



    // MARK: - Actions

    private func handleSymbolTap(_ icon: AppIcon) {
        if icon.requiresPremium && !hasPremiumAccess {
            showPaywall = true
        } else {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedIcon = icon
            }
        }
    }

    private func changeIcon() {
        isChangingIcon = true

        iconManager.setIcon(selectedIcon, hasPremiumAccess: hasPremiumAccess) { result in
            DispatchQueue.main.async {
                isChangingIcon = false

                switch result {
                case .success:
                    // Haptic feedback
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.success)

                case .failure(let error):
                    print("Failed to change icon: \(error)")
                    switch error {
                    case .premiumRequired:
                        errorMessage = "This icon requires premium access."
                    case .changeNotSupported:
                        errorMessage = "Changing app icons is not supported on this device."
                    case .changeFailed(let underlyingError):
                        errorMessage = "Failed to change icon: \(underlyingError.localizedDescription)"
                    }
                    showErrorAlert = true
                }
            }
        }
    }
}

// MARK: - Preview
#Preview("Light Mode") {
    AppIconCustomizerView()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    AppIconCustomizerView()
        .preferredColorScheme(.dark)
}
