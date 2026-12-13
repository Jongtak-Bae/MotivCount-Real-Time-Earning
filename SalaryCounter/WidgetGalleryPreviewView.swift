//
//  WidgetGalleryPreviewView.swift
//  SalaryCounter
//
//  Created by Claude on 2026-01-28.
//

import SwiftUI
import WidgetKit

struct WidgetGalleryPreviewView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var earningModel: EarningModel
    @ObservedObject var storeManager: StoreManager

    let widgetName: String
    let widgetIndex: Int
    let hasPremiumAccess: Bool

    @Binding var selectedWidgetViewList: [String]
    @Binding var startTime: Date
    @Binding var endTime: Date

    var onAddWidget: () -> Void
    var onShowPaywall: () -> Void

    @State private var isAdding: Bool = false
    @State private var showCheckmark: Bool = false
    @State private var selectedTheme: WidgetTheme = .theme1
    @State private var originalTheme: WidgetTheme? // Store original theme to restore on dismiss
    @State private var showStorePayWall: Bool = false

    var body: some View {
        ZStack {
            // Background color matching widget theme hue with saturation 10%, brightness 90%
            getBackgroundColor()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Widget preview centered
                ZStack {
                    let isPremiumWidget = widgetIndex >= 4
                    let needsUpgrade = isPremiumWidget && !hasPremiumAccess

                    SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(
                        date: Date(),
                        isPremium: hasPremiumAccess,
                        isOff: false,
                        startTime: startTime,
                        endTime: endTime,
                        currentEarned: earningModel.currentEarned,
                        progress: earningModel.progress,
                        showCongratulations: false,
                        widgetFace: WidgetFace(id: widgetName),
                        forceDefaultTheme: false)
                    )
                    .frame(width: 158, height: 158)
                    .background(
                        selectedTheme.colors(for: widgetName).backgroundView()
                    )
                    .cornerRadius(28)
                    .scaleEffect(1.3)
                    .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 8)
                    .overlay{
                        if needsUpgrade {
                            RoundedRectangle(cornerRadius: 28)
                                .fill(.white.opacity(0.6))
                                .scaleEffect(1.3)
                        }
                    }
//                    .opacity(needsUpgrade ? 0.6 : 1.0)

                    // Lock icon for premium widgets when user is free
                    if needsUpgrade {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(16)
                            .background(Circle().fill(Color.black.opacity(0.5)))
                            .scaleEffect(1.3)
                    }
                }

                Spacer()

                // Color selection and button at bottom
                colorSelectionWithButton
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .foregroundColor(Color("Primary"))
                }
            }
            ToolbarItem(placement: .principal) {
                Text(NSLocalizedString(widgetName, comment: ""))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.primary)
            }
        }
        .onAppear {
            // Save the original theme to restore on dismiss
            originalTheme = loadSelectedTheme(for: widgetName)

            // Load previously selected theme for this widget type
            if let savedTheme = loadSelectedTheme(for: widgetName) {
                selectedTheme = savedTheme
            } else {
                selectedTheme = WidgetTheme.defaultTheme(for: widgetName)
            }

            // Temporarily save to UserDefaults so preview shows correct theme
            saveSelectedThemeTemporarily(theme: selectedTheme, for: widgetName)
        }
        .onDisappear {
            // If not adding (dismiss without adding), restore original theme
            if !isAdding {
                if let original = originalTheme {
                    saveSelectedThemeTemporarily(theme: original, for: widgetName)
                } else {
                    // Remove theme if there was no original
                    UserDefaults(suiteName: "group.salarycounter")?.removeObject(forKey: "widgetTheme_\(widgetName)")
                    WidgetCenter.shared.reloadAllTimelines()
                }
            }
        }
        .sheet(isPresented: $showStorePayWall) {
            PaywallView(storeManager: storeManager, showStorePayWall: $showStorePayWall)
        }
    }

    // MARK: - Views

    private var colorSelectionWithButton: some View {
        VStack(spacing: 0) {
            VStack(spacing: 24) {
                // "Choose Color" label
                Text("Choose Color")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(.secondary)
                    .tracking(-0.23)

                // List of theme options
                let availableThemes = WidgetTheme.availableThemes(for: widgetName)

                HStack(spacing: 32) {
                    ForEach(availableThemes) { theme in
                        let themeColors = theme.colors(for: widgetName)
                        let isSelected = selectedTheme == theme

                        ZStack {
                            Circle()
                                .fill(themeColors.previewColor)
                                .frame(width: 52, height: 52)
                                .overlay(
                                    Circle()
                                        .strokeBorder(Color.black, lineWidth: isSelected ? 4 : 0)
                                )

                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.white)
                                    .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                            }
                        }
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedTheme = theme
                            }
                            // Temporarily save to UserDefaults so widget preview updates
                            saveSelectedThemeTemporarily(theme: theme, for: widgetName)
                        }
                    }
                }

                // Add to My Widget Button
                addButton
                    .padding(.top, 8)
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

    private var addButton: some View {
        let isAlreadyAdded = selectedWidgetViewList.contains(where: { $0 == widgetName })
        let isPremiumWidget = widgetIndex >= 4
        let needsUpgrade = isPremiumWidget && !hasPremiumAccess

        return Button(action: {
            addToMyWidget()
        }) {
            HStack(spacing: 8) {
                if showCheckmark {
                    Image(systemName: "checkmark")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color("White"))
                        .transition(.scale.combined(with: .opacity))
                } else {
                    // Show lock icon for premium widgets when user is free
                    if needsUpgrade {
                        Image(systemName: "lock.open.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    }

                    Text(needsUpgrade ? "Unlock This Face" : (isAlreadyAdded ? "Already Added" : "Add to My Widget"))
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(showCheckmark ? Color.green : (isAlreadyAdded ? Color.gray : Color.black))
            .cornerRadius(16)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: showCheckmark)
        }
        .disabled(isAlreadyAdded || isAdding)
        .opacity(isAlreadyAdded ? 0.6 : 1.0)
    }

    // MARK: - Functions

    // Get background color with widget hue, saturation 10%, brightness 90%
    private func getBackgroundColor() -> Color {
        let baseColor = selectedTheme.colors(for: widgetName).previewColor

        // Convert to UIColor to extract HSB components
        let uiColor = UIColor(baseColor)
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 0

        uiColor.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)

        // Create new color with same hue, but saturation 10% and brightness 90%
        return Color(hue: Double(hue), saturation: 0.1, brightness: 0.9)
    }

    private func addToMyWidget() {
        // Check if widget is already added
        if selectedWidgetViewList.contains(where: { $0 == widgetName }) {
            // Widget already exists, just dismiss
            presentationMode.wrappedValue.dismiss()
            return
        }

        // Check if widget is premium (index >= 3) and user doesn't have premium access
        if widgetIndex >= 4 && !hasPremiumAccess {
            showStorePayWall = true
            return
        }

        // Start adding animation
        isAdding = true

        // Save the selected theme for this widget - only when adding
        saveSelectedTheme(theme: selectedTheme, for: widgetName)

        // Add widget
        onAddWidget()

        // Show checkmark with animation
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            showCheckmark = true
        }

        // Dismiss sheet after animation completes
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            presentationMode.wrappedValue.dismiss()
        }
    }

    // Load the saved theme for a specific widget type
    func loadSelectedTheme(for widgetName: String) -> WidgetTheme? {
        if let themeRawValue = UserDefaults(suiteName: "group.salarycounter")?.string(forKey: "widgetTheme_\(widgetName)"),
           let theme = WidgetTheme(rawValue: themeRawValue) {
            return theme
        }
        return nil
    }

    // Temporarily save theme for preview (can be restored)
    func saveSelectedThemeTemporarily(theme: WidgetTheme, for widgetName: String) {
        UserDefaults(suiteName: "group.salarycounter")?.set(theme.rawValue, forKey: "widgetTheme_\(widgetName)")
        // Save theme colors for widget to use
        let themeColors = theme.colors(for: widgetName)
        let uiColor = UIColor(themeColors.background)
        if let colorComponents = uiColor.cgColor.components {
            UserDefaults(suiteName: "group.salarycounter")?.set(colorComponents, forKey: "backgroundColor_\(widgetName)")
        }
        WidgetCenter.shared.reloadAllTimelines()
    }

    // Save the selected theme for a specific widget type (permanent)
    func saveSelectedTheme(theme: WidgetTheme, for widgetName: String) {
        UserDefaults(suiteName: "group.salarycounter")?.set(theme.rawValue, forKey: "widgetTheme_\(widgetName)")
        // Save theme colors for widget to use
        let themeColors = theme.colors(for: widgetName)
        let uiColor = UIColor(themeColors.background)
        if let colorComponents = uiColor.cgColor.components {
            UserDefaults(suiteName: "group.salarycounter")?.set(colorComponents, forKey: "backgroundColor_\(widgetName)")
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
}

#Preview {
    WidgetGalleryPreviewView(
        earningModel: EarningModel(),
        storeManager: StoreManager(),
        widgetName: "Radio",
        widgetIndex: 0,
        hasPremiumAccess: false,
        selectedWidgetViewList: .constant([""]),
        startTime: .constant(Date()),
        endTime: .constant(Date()),
        onAddWidget: {},
        onShowPaywall: {}
    )
}
