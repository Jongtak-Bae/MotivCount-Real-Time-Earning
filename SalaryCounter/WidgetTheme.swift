//
//  WidgetTheme.swift
//  SalaryCounter
//
//  Created for MotivCount theme system
//

import SwiftUI

// MARK: - Gradient Type
enum GradientType {
    case linear(startPoint: UnitPoint, endPoint: UnitPoint)
    case radial(center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat)
}

// MARK: - Theme Model
enum WidgetTheme: String, CaseIterable, Identifiable {
    case theme1 = "Theme1"
    case theme2 = "Theme2"
    case theme3 = "Theme3"
    case theme4 = "Theme4"

    var id: String { rawValue }

    var displayName: String { rawValue }

    // Get default theme for a widget face
    static func defaultTheme(for widgetFace: String) -> WidgetTheme {
        switch widgetFace {
        case "Progress Ring", "Money Money", "Progress Dot", "Progress Circle", "Progress Bar Glass", "Progress Bar", "Dollars", "Minimal":
            return .theme1
        case "Game Life":
            return .theme1
        case "Gold Coin":
            return .theme1
        case "Vintage":
            return .theme1
        case "CLI":
            return .theme1
        case "Digi Pet":
            return .theme1
        case "Scale":
            return .theme1
        case "Calculator":
            return .theme1
        case "Radio":
            return .theme1
        default:
            return .theme1
        }
    }

    // Get available themes for a specific widget face
    static func availableThemes(for widgetFace: String) -> [WidgetTheme] {
        switch widgetFace {
        case "Game Life", "Digi Pet":
            return [.theme1, .theme2, .theme3, .theme4]
        case "Progress Bar", "CLI", "Calculator":
            return [.theme1, .theme2]  // Only 2 themes supported
        case "Gold Coin", "Dollars", "Vintage", "Scale", "Radio", "Minimal","Progress Bar Glass", "FIFA26 USA", "FIFA26 CA", "FIFA26 ARG", "FIFA26 GER", "FIFA26 ITA", "Christmas", "newYear":
            return [.theme1]
        case "Progress Circle" :
            return [.theme1, .theme2, .theme3]  // 3 themes
        default:
            return [.theme1, .theme2, .theme3]
        }
    }

    // Get theme colors for a specific widget face
    func colors(for widgetFace: String) -> WidgetThemeColors {
        switch widgetFace {
        case "Progress Ring":
            return progressRingColors()
        case "Money Money":
            return moneyMoneyColors()
        case "Progress Dot":
            return progressDotColors()
        case "Progress Circle":
            return progressCircleColors()
        case "Progress Bar Glass":
            return progressBarGlassColors()
        case "Progress Bar":
            return progressBarColors()
        case "Dollars":
            return dollarsColors()
        case "Game Life":
            return gameLifeColors()
        case "Gold Coin":
            return goldCoinColors()
        case "Vintage":
            return vintageColors()
        case "CLI":
            return cliColors()
        case "Digi Pet":
            return digiPetColors()
        case "Scale":
            return scaleColors()
        case "Calculator":
            return calculatorColors()
        case "Radio":
            return radioColors()
        case "Minimal":
            return minimalColor()
        case "FIFA26 USA":
            return fifa26USAColors()
        case "FIFA26 CA":
            return fifa26CAColors()
        case "FIFA26 ARG":
            return fifa26ARGColors()
        case "FIFA26 GER":
            return fifa26GERColors()
        case "FIFA26 ITA":
            return fifa26ITAColors()
        case "Christmas":
            return WidgetThemeColors(background: Color(hex: 0xF7F7F7), textPrimary: Color(hex: 0x9E001E))
        case "newYear":
            return WidgetThemeColors(background: Color(hex: 0xE7E1D7), textPrimary: Color(hex: 0xD92C23))
        default:
            return WidgetThemeColors()
        }
    }

    // MARK: - Progress Ring Theme Colors
    private func progressRingColors() -> WidgetThemeColors {
        switch self {
        case .theme1:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xE1F6E3), Color(hex: 0xB8D2BA)],  // light green
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                ringColor: Color(hex: 0x0E8D1B),   // green
                trackColor: Color(hex: 0x0E8D1B).opacity(0.2),
                textPrimary: Color(hex: 0x1A1A1A),
                textSecondary: Color(hex: 0x1A1A1A).opacity(0.6)
               
            )
        case .theme2:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0x22A32F), Color(hex: 0x268930)],  // green
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                ringColor: Color(hex: 0xFCF438),   // Yellow
                trackColor: Color.black.opacity(0.2),
                textPrimary: Color.white, // White
                textSecondary: Color.white.opacity(0.6)
            )
        case .theme3:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0x2C2D30), Color(hex: 0x131315)],
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                ringColor: Color(hex: 0x22A32F),   // Green
                trackColor: Color.white.opacity(0.2),
                textPrimary: Color.white,
                textSecondary: Color.white.opacity(0.6)
            )
        case .theme4:
            return WidgetThemeColors()  // Not used for this widget
        }
    }

    // MARK: - Money Money Theme Colors
    private func moneyMoneyColors() -> WidgetThemeColors {
        switch self {
        case .theme1:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xEBE5F6), Color(hex: 0xC8BADF)],  // Light purple
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                accentColor: Color(hex: 0x5A5A5A), // Darker Grey
                textPrimary: Color(hex: 0x7141C0),
                textSecondary: Color(hex: 0x7141C0).opacity(0.6)
                
            )
        case .theme2:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0x8A56DE), Color(hex: 0x6F3FBE)],  // purple
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                accentColor: Color(hex: 0xFFAA00), // Golden
                textPrimary: Color.white,
                textSecondary: Color.white.opacity(0.6)
            )
        case .theme3:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0x2C2D30), Color(hex: 0x131315)],
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                accentColor: Color(hex: 0x1A1A1A), // Very Dark Grey
                textPrimary: Color.white,
                textSecondary: Color.white.opacity(0.8)
            )
        case .theme4:
            return WidgetThemeColors()  // Not used for this widget
        }
    }

    // MARK: - Progress Dot Theme Colors
    private func progressDotColors() -> WidgetThemeColors {
        switch self {
        case .theme1:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xFFE7DD), Color(hex: 0xF8CEBC)],
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                dotColor: Color(hex: 0xE87645),
                textPrimary: Color(hex: 0x1A1A1A),
                textSecondary: Color(hex: 0x1A1A1A).opacity(0.6)

            )
        case .theme2:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xE87645), Color(hex: 0xD85821)],  //orange
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                dotColor: Color.white,
                textPrimary: Color.white,
                textSecondary: Color.white.opacity(0.6)
            )
        case .theme3:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0x2C2D30), Color(hex: 0x131315)],
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                dotColor: Color(hex: 0xE87645),
                textPrimary: Color.white,
                textSecondary: Color.white.opacity(0.8)
            )
        case .theme4:
            return WidgetThemeColors()  // Not used for this widget
        }
    }

    // MARK: - Progress Circle Theme Colors
    private func progressCircleColors() -> WidgetThemeColors {
        switch self {
        case .theme1:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xDDE9FF), Color(hex: 0xBCC3F8)],  // Light blue
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                ringColor: Color(hex: 0x5B6D9E),   // Dark blue
                trackColor: Color(hex: 0x5B6D9E).opacity(0.2),
                textPrimary: Color(hex: 0x1A1A1A),
                textSecondary: Color(hex: 0x1A1A1A).opacity(0.5)
            )
        case .theme2:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0x647ED4), Color(hex: 0x4961B0)],  // dark blue
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                ringColor: .white,
                trackColor: .black.opacity(0.2),
                textPrimary: .white,
                textSecondary: .white.opacity(0.5)
            )
        case .theme3:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0x3E3F42), Color(hex: 0x1C1D1E)],  // black
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                ringColor: .white,
                trackColor: .black.opacity(0.2),
                textPrimary: .white,
                textSecondary: .white.opacity(0.5)
            )
        case .theme4:
            return WidgetThemeColors()  // Not used for this widget
        }
    }

    // MARK: - Progress Bar Glass Theme Colors
    private func progressBarGlassColors() -> WidgetThemeColors {
        switch self {
        case .theme1:
            return WidgetThemeColors(
                background: Color(hex: 0xEAF4FF),
                backgroundGradient: [Color(hex: 0xFFFFFF), Color(hex: 0xEAF4FF)],  // White to light blue
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                progressColor: Color.clear,  // Not used - we use progressGradient instead
                progressGradient: [Color(hex: 0xB2DEFF).opacity(0.6), Color(hex: 0x27577B).opacity(0.6)],  // Blue glass gradient
                textPrimary: Color(hex: 0x859AAA),
                textSecondary: Color(hex: 0x859AAA).opacity(0.5)
            )
        case .theme2:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xFFFFFF), Color(hex: 0xFFEAF4)],  // White to light pink
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                progressColor: Color.clear,
                progressGradient: [Color(hex: 0xFFB2DE).opacity(0.6), Color(hex: 0x7B2757).opacity(0.6)],  // Pink glass gradient
                textPrimary: Color(hex: 0xAA859A),
                textSecondary: Color(hex: 0xAA859A).opacity(0.5)
            )
        case .theme3:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xFFFFFF), Color(hex: 0xF4FFEA)],  // White to light green
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                progressColor: Color.clear,
                progressGradient: [Color(hex: 0xDEFFB2).opacity(0.6), Color(hex: 0x577B27).opacity(0.6)],  // Green glass gradient
                textPrimary: Color(hex: 0x9AAA85),
                textSecondary: Color(hex: 0x9AAA85).opacity(0.5)
            )
        case .theme4:
            return WidgetThemeColors()  // Not used for this widget
        }
    }

    // MARK: - Progress Bar Theme Colors (Only Theme1 and Theme2 supported)
    private func progressBarColors() -> WidgetThemeColors {
        switch self {
        case .theme1:
            return WidgetThemeColors(
                background: Color(hex: 0x19191C),
                progressColor: Color(hex: 0xC0F529),
                progressGradient: [Color(hex: 0x708F18), Color(hex: 0xC0F529)], // Green gradient
                textPrimary: Color.white,
                textSecondary: Color.white.opacity(0.6)
            )
        case .theme2:
            return WidgetThemeColors(
                background: Color(hex: 0xB1DF2F),
                progressColor: Color(hex: 0x000000),
                progressGradient: [Color(hex: 0x000000), Color(hex: 0x3E3E3E)], // Dark gradient
                textPrimary: Color(hex: 0x030303),
                textSecondary: Color(hex: 0x030303).opacity(0.6)
            )
        case .theme3, .theme4:
            // Not supported - fallback to theme1
            return WidgetThemeColors(
                background: Color(hex: 0x19191C),
                progressColor: Color(hex: 0xC0F529),
                progressGradient: [Color(hex: 0xC0F529), Color(hex: 0x708F18)], // Green gradient
                textPrimary: Color.white,
                textSecondary: Color.white.opacity(0.6)
            )
        }
    }

    // MARK: - Dollars Theme Colors
    private func dollarsColors() -> WidgetThemeColors {
        switch self {
        case .theme1:
            return WidgetThemeColors(
                background: Color(hex: 0xF7F7DFF),
                accentColor: Color(hex: 0xFFAA00),
                textPrimary: Color(hex: 0xFFFFFF),
                textSecondary: Color.white.opacity(0.6)
            )
        case .theme2:
            return WidgetThemeColors(
             
            )
        case .theme3:
            return WidgetThemeColors(
              
            )
        case .theme4:
            return WidgetThemeColors()  // Not used for this widget
        }
    }

    // MARK: - Game Life Theme Colors
    private func gameLifeColors() -> WidgetThemeColors {
        switch self {
        case .theme1:
            return WidgetThemeColors(
                background: Color(hex: 0xCFD7E5),
                backgroundGradient: [Color(hex: 0xD7D7D7), Color(hex: 0xBCBCBC)], //grey
                accentGradient: [Color(hex: 0x8B839D), Color(hex: 0x686277)],// purple
                imageSuffix: nil
            )
        case .theme2:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xEBBF37), Color(hex: 0xD8AF33)], //yellow
                accentGradient: [Color(hex: 0x3E3E3E), Color(hex: 0x383838)], // dark grey
                imageSuffix: "-black" // Use -black suffix images
            )
        case .theme3:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xEB3737), Color(hex: 0xAD2C2C)], //red
                accentGradient: [Color(hex: 0x3E3E3E), Color(hex: 0x383838)], // dark grey
                imageSuffix: "-black" // Use -black suffix images
            )
            
        case .theme4:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0x377FEB), Color(hex: 0x275DB5)], //blue
                accentGradient: [Color(hex: 0x3E3E3E), Color(hex: 0x383838)], // dark grey
                imageSuffix: "-black" // Use -black suffix images
            )
        }
    }

    // MARK: - Gold Coin Theme Colors
    private func goldCoinColors() -> WidgetThemeColors {
        switch self {
        case .theme1:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xC300B6), Color(hex: 0xE44AD9), Color(hex: 0xFFFFFF)],
                gradientType: .radial(center: UnitPoint(x: 0.7, y: 0.1), startRadius: 5, endRadius: 150),
                textPrimary: .white,
                textSecondary: .white.opacity(0.8)
            )
        case .theme2:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xFFD700), Color(hex: 0xFFA500), Color(hex: 0xFFFFFF)],
                gradientType: .radial(center: UnitPoint(x: 0.7, y: 0.1), startRadius: 5, endRadius: 150),
                textPrimary: .white,
                textSecondary: .white.opacity(0.8)
            )
        case .theme3:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0x1E90FF), Color(hex: 0x87CEEB), Color(hex: 0xFFFFFF)],
                gradientType: .radial(center: UnitPoint(x: 0.7, y: 0.1), startRadius: 5, endRadius: 150),
                textPrimary: .white,
                textSecondary: .white.opacity(0.8)
            )
        case .theme4:
            return WidgetThemeColors()  // Not used
        }
    }

    // MARK: - Vintage Theme Colors
    private func vintageColors() -> WidgetThemeColors {
        switch self {
        case .theme1:
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xD8D1B5), Color(hex: 0xB2AE8E)],
                gradientType: .linear(startPoint: .top, endPoint: .bottom),
                textPrimary: Color.black.opacity(0.6),
                textSecondary: Color.black.opacity(0.6)
            )
        case .theme2:
            return WidgetThemeColors(
             
            )
        case .theme3:
            return WidgetThemeColors(
             
            )
        case .theme4:
            return WidgetThemeColors()  // Not used
        }
    }

    // MARK: - CLI Theme Colors
    private func cliColors() -> WidgetThemeColors {
        switch self {
        case .theme1:
            return WidgetThemeColors(
                background: Color(hex: 0x1B1B1D),
                textPrimary: Color(hex: 0x40B24A),  // Green terminal text
                textSecondary: Color(hex: 0xFFCB67)  // Yellow terminal text
            )
        case .theme2:
            return WidgetThemeColors(
                background: Color(hex: 0xFFDD9A),
                textPrimary: Color(hex: 0x967025),
                textSecondary: Color(hex: 0x49433F)
            )
        case .theme3:
            return WidgetThemeColors()// Not used
        case .theme4:
            return WidgetThemeColors()  // Not used
        }
    }

    // MARK: - Digi Pet Theme Colors
    private func digiPetColors() -> WidgetThemeColors {
        switch self {
        case .theme1:  // Blue
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xBEDDF4), Color(hex: 0x799FBC)],  // Light blue to darker blue
                gradientType: .linear(startPoint: .top, endPoint: .bottom),
                accentGradient: [Color(hex: 0xC2DBED), Color(hex: 0x516C7E)]

            )
        case .theme2:  // Yellow
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xF4E8BE), Color(hex: 0xBCB379)],  // Light yellow to golden yellow
                gradientType: .linear(startPoint: .top, endPoint: .bottom),
                accentGradient: [Color(hex: 0xEDECC2), Color(hex: 0x7E7751)]
            )
        case .theme3:  // Pink
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xF4BEBE), Color(hex: 0xBC7979)],  // Light pink to darker pink
                gradientType: .linear(startPoint: .top, endPoint: .bottom),
                accentGradient: [Color(hex: 0xEDC2C2), Color(hex: 0x7E5151)]
            )
        case .theme4:  // Green
            return WidgetThemeColors(
                background: .clear,
                backgroundGradient: [Color(hex: 0xBEF4C8), Color(hex: 0x79BC85)],  // Light green to darker green
                gradientType: .linear(startPoint: .top, endPoint: .bottom),
                accentGradient: [Color(hex: 0xC2EDCA), Color(hex: 0x517E59)]
            )
        }
    }

    // MARK: - Scale Theme Colors
    private func scaleColors() -> WidgetThemeColors {
        // Only theme1 - Gray/Silver (default from Figma)
        return WidgetThemeColors(
            background: Color(hex: 0xCFD7E5),
            backgroundGradient: [Color(hex: 0xDAE2E6), Color(hex: 0xC3CBD0)],
            gradientType: .linear(startPoint: .top, endPoint: .bottom),
            textPrimary: Color.black.opacity(0.8),
            textSecondary: Color.black.opacity(0.6)
        )
    }

    // MARK: - Calculator Theme Colors
    private func calculatorColors() -> WidgetThemeColors {
        switch self {
        case .theme1:  // Blue
            return WidgetThemeColors(
                background: Color(hex: 0x485D6E),
                backgroundGradient: [Color(hex: 0x6792B5), Color(hex: 0x485D6E)],
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                accentGradient: [Color(hex: 0x444248), Color(hex: 0x36353A)],
                accentColor: Color(hex: 0xEE7E91),
                button: Color(hex: 0xB0C3D6),

            )
        case .theme2:  // Grey
            return WidgetThemeColors(
                background: Color(hex: 0xCFD7E5),
                backgroundGradient: [Color(hex: 0xB6B6B6), Color(hex: 0x797979)],
                gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
                accentGradient: [Color(hex: 0x908F94), Color(hex: 0x5B5A5E)],
                accentColor: Color(hex: 0xE7985B),
                button: Color(hex: 0xC5C7C8),

            )
        default:
            return calculatorColors()  // Fallback to theme1
        }
    }

    // MARK: - Radio Theme Colors
    private func radioColors() -> WidgetThemeColors {
        // Only theme1 - Light green (default from Figma)
        return WidgetThemeColors(
            background: .clear,
            backgroundGradient: [Color(hex: 0xE3ECE0), Color(hex: 0xD1E1CB)],
            gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
            textPrimary: Color(hex: 0xCCCCCC),
            textSecondary: Color(hex: 0xCCCCCC)
        )
    }

    // MARK: - FIFA26 USA Theme Colors
    private func fifa26USAColors() -> WidgetThemeColors {
        return WidgetThemeColors(
            background: Color(hex: 0xF8E8E8),
            textPrimary: Color(hex: 0xE63D3D),
            textSecondary: Color(hex: 0x3D4F79)
        )
    }

    // MARK: - FIFA26 CA Theme Colors
    private func fifa26CAColors() -> WidgetThemeColors {
        return WidgetThemeColors(
            background: Color(hex: 0xC13A3A),
            textPrimary: Color(hex: 0xE63D3D),
            textSecondary: Color(hex: 0x2C2C2C)
        )
    }

    // MARK: - FIFA26 ARG Theme Colors
    private func fifa26ARGColors() -> WidgetThemeColors {
        return WidgetThemeColors(
            background: Color(hex: 0xF4F7FF),
            textPrimary: Color(hex: 0xB59D55),
            textSecondary: Color(hex: 0x47577A)
        )
    }

    // MARK: - FIFA26 GER Theme Colors
    private func fifa26GERColors() -> WidgetThemeColors {
        return WidgetThemeColors(
            background: Color(hex: 0xF4F7FF),
            textPrimary: Color(hex: 0x9F2E29),
            textSecondary: Color(hex: 0x343132)
        )
    }

    // MARK: - FIFA26 ITA Theme Colors
    private func fifa26ITAColors() -> WidgetThemeColors {
        return WidgetThemeColors(
            background: Color(hex: 0x4872D4),
            textPrimary: Color(hex: 0xEAC785),
            textSecondary: Color(hex: 0xEAC785)
        )
    }
}
// MARK: - Minimal Theme Colors
private func minimalColor() -> WidgetThemeColors {
    // Only theme1 - Light green (default from Figma)
    return WidgetThemeColors(
        background: .clear,
        backgroundGradient: [Color(hex: 0xE3ECE0), Color(hex: 0xD1E1CB)],
        gradientType: .linear(startPoint: .topLeading, endPoint: .bottomTrailing),
        textPrimary: Color(hex: 0xCCCCCC),
        textSecondary: Color(hex: 0xCCCCCC)
    )
}

// MARK: - Theme Colors Container
struct WidgetThemeColors {
    var background: Color = .clear
    var backgroundGradient: [Color]? = nil  // If set, use gradient instead of solid color
    var gradientType: GradientType = .linear(startPoint: .topLeading, endPoint: .bottomTrailing)
    var accentGradient: [Color]? = nil 
    var lcdScreen: Color? = nil        // For Game Life LCD screen
    var ringColor: Color? = nil        // For Progress Ring
    var trackColor: Color? = nil       // For Progress Ring
    var dotColor: Color? = nil         // For Progress Dot
    var progressColor: Color? = nil    // For Progress Bar (solid color fallback)
    var progressGradient: [Color]? = nil // For Progress Bar gradient
    var accentColor: Color? = nil      // For Money Money, Dollars
    var textPrimary: Color = .white
    var textSecondary: Color = .white.opacity(0.8)
    var button: Color? = nil

    // Image asset names
    var imageSuffix: String? = nil     // Suffix to append to image names (e.g., "-grey", "-black")
}

// MARK: - Helper Extensions
extension WidgetThemeColors {
    /// Returns the preview color for theme selection circles
    var previewColor: Color {
        if background != .clear {
            return background
        } else if let firstGradientColor = backgroundGradient?.first {
            return firstGradientColor
        } else {
            return .gray // Fallback
        }
    }

    /// Returns the themed image name by appending suffix
    /// Example: getImageName("widget-face-game-plus") -> "widget-face-game-plus-grey"
    func getImageName(_ baseName: String) -> String {
        if let suffix = imageSuffix {
            return "\(baseName)\(suffix)"
        }
        return baseName
    }

    /// Renders the background view based on whether gradient or solid color is used
    @ViewBuilder
    func backgroundView() -> some View {
        if let gradientColors = backgroundGradient, !gradientColors.isEmpty {
            switch gradientType {
            case .linear(let start, let end):
                LinearGradient(
                    colors: gradientColors,
                    startPoint: start,
                    endPoint: end
                )
            case .radial(let center, let startRadius, let endRadius):
                RadialGradient(
                    gradient: Gradient(colors: gradientColors),
                    center: center,
                    startRadius: startRadius,
                    endRadius: endRadius
                )
            }
        } else if background != .clear {
            background
        } else {
            // Fallback color if both gradient and background are empty/clear
            Color.red
        }
    }
}

