//
//  Extensions.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-09-14.
//

import Foundation
import SwiftUI
import UIKit
import WidgetKit

// Used for creating colors using hex codes.
extension Color {
    init(hex: Int, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 08) & 0xff) / 255,
            blue: Double((hex >> 00) & 0xff) / 255,
            opacity: opacity
        )
    }
}

//used as an extension of Date type
extension Date: RawRepresentable {
    public var rawValue: String {
        self.timeIntervalSinceReferenceDate.description
    }
    
    public init?(rawValue: String) {
        self = Date(timeIntervalSinceReferenceDate: Double(rawValue) ?? 0.0)
    }
}

// used by Watch Face Intent to fetch data
extension Notification.Name {
    static let userDefaultsChanged = Notification.Name("userDefaultsChanged")
}



//Custom type
enum DayOfWeek: String, CaseIterable, Identifiable {
    case monday = "Mon"
    case tuesday = "Tue"
    case wednesday = "Wed"
    case thursday = "Thu"
    case friday = "Fri"
    case saturday = "Sat"
    case sunday = "Sun"
    
    var id: String { self.rawValue }
}

extension DayOfWeek {
    var localizedName: String {
        return NSLocalizedString(self.rawValue, comment: "Day of the week")
    }
}

enum SalaryType: String, CaseIterable, Identifiable {
    case weekly = "Weekly"
    case biWeekly = "Bi-weekly"
    case monthly = "Monthly"
    case yearly = "Yearly"
    
    var id: String { self.rawValue }
}

extension SalaryType {
    var localizedName: String {
        return NSLocalizedString(self.rawValue, comment: "Salary Type")
    }
}

//a shared function that compares now and given startTime & endTime to calculate progress between 0 to 1
struct ProgressCalculator {
    static  func calculateProgress(startTime: Date, endTime: Date, currentTime: Date? = nil) -> Double {
        let now = currentTime ?? Date()

        // Handle overnight shifts (e.g. 23:00-01:00): adjust endTime to next day
        let adjustedEndTime: Date
        if endTime <= startTime {
            adjustedEndTime = endTime.addingTimeInterval(24 * 3600)
        } else {
            adjustedEndTime = endTime
        }

        let totalTime = adjustedEndTime.timeIntervalSince(startTime)
        guard totalTime > 0 else { return 0 }

        let currentTimeElapsed = now.timeIntervalSince(startTime)

        if isDifferentDate(from: startTime) {
            return 0
        }
        if currentTimeElapsed < 0 {
            return 0
        } else if currentTimeElapsed >= totalTime {
            return 1
        } else {
            return currentTimeElapsed / totalTime
        }
    }

}

// shared function to calcalate earnings
struct EarningsCalculator {
    static func calculateCurrentEarned(startTime: Date, endTime: Date, hourlyWage: Double, currentTime: Date? = nil) -> (earned: Double, showCongratulations: Bool) {

        let now = currentTime ?? Date()

        // Handle overnight shifts (e.g. 23:00-01:00): adjust endTime to next day
        let adjustedEndTime: Date
        if endTime <= startTime {
            adjustedEndTime = endTime.addingTimeInterval(24 * 3600)
        } else {
            adjustedEndTime = endTime
        }

        //check if now is a new day, if so, reset earnings
        if isDifferentDate(from: startTime) {
            return (0.0, false)
        }

        // If now is after endTime, calculate full shift earnings
        if now >= adjustedEndTime {
            let timeInterval = adjustedEndTime.timeIntervalSince(startTime)
            let earned = max(0, timeInterval / 3600 * hourlyWage)
            return (earned, true)
        }

        // If now is before startTime, earnings should be 0
        guard now >= startTime else {
            return (0.0, false)
        }

        // Calculate the time interval between startTime and now
        let timeInterval = now.timeIntervalSince(startTime)
        let earned = max(0, timeInterval / 3600 * hourlyWage)

        return (earned, false)
    }

}

// Check if `now` and the given `date` are on different days
func isDifferentDate(from date: Date) -> Bool {
    let now = Date()
    return !Calendar.current.isDate(now, inSameDayAs: date)
}

func getLocalCurrencySymbol() -> String? {
    let locale = Locale.current
    let localCurrencySymbol = locale.currencySymbol

    return localCurrencySymbol

}

// MARK: - Localized Apple URL Helper
func getLocalizedAppleURL(path: String) -> URL {
    // Get the device's preferred language
    let preferredLanguage = Locale.preferredLanguages.first ?? "en"

    // Map language codes to Apple's locale format
    // Apple uses formats like "en-us", "ja-jp", "zh-cn", "fr-fr", etc.
    let languageCode: String

    if preferredLanguage.hasPrefix("en") {
        // English variants - map to appropriate region
        if preferredLanguage.contains("CA") {
            languageCode = "en-ca"
        } else if preferredLanguage.contains("GB") {
            languageCode = "en-gb"
        } else if preferredLanguage.contains("AU") {
            languageCode = "en-au"
        } else {
            languageCode = "en-us"
        }
    } else if preferredLanguage.hasPrefix("zh") {
        // Chinese variants
        if preferredLanguage.contains("Hans") || preferredLanguage.contains("CN") {
            languageCode = "zh-cn"  // Simplified Chinese
        } else {
            languageCode = "zh-tw"  // Traditional Chinese
        }
    } else if preferredLanguage.hasPrefix("ja") {
        languageCode = "ja-jp"
    } else if preferredLanguage.hasPrefix("ko") {
        languageCode = "ko-kr"
    } else if preferredLanguage.hasPrefix("fr") {
        if preferredLanguage.contains("CA") {
            languageCode = "fr-ca"
        } else {
            languageCode = "fr-fr"
        }
    } else if preferredLanguage.hasPrefix("de") {
        languageCode = "de-de"
    } else if preferredLanguage.hasPrefix("es") {
        if preferredLanguage.contains("MX") {
            languageCode = "es-mx"
        } else {
            languageCode = "es-es"
        }
    } else if preferredLanguage.hasPrefix("it") {
        languageCode = "it-it"
    } else if preferredLanguage.hasPrefix("pt") {
        if preferredLanguage.contains("BR") {
            languageCode = "pt-br"
        } else {
            languageCode = "pt-pt"
        }
    } else if preferredLanguage.hasPrefix("ru") {
        languageCode = "ru-ru"
    } else if preferredLanguage.hasPrefix("nl") {
        languageCode = "nl-nl"
    } else if preferredLanguage.hasPrefix("sv") {
        languageCode = "sv-se"
    } else if preferredLanguage.hasPrefix("da") {
        languageCode = "da-dk"
    } else if preferredLanguage.hasPrefix("fi") {
        languageCode = "fi-fi"
    } else if preferredLanguage.hasPrefix("no") {
        languageCode = "no-no"
    } else if preferredLanguage.hasPrefix("pl") {
        languageCode = "pl-pl"
    } else if preferredLanguage.hasPrefix("tr") {
        languageCode = "tr-tr"
    } else if preferredLanguage.hasPrefix("ar") {
        languageCode = "ar-sa"
    } else if preferredLanguage.hasPrefix("th") {
        languageCode = "th-th"
    } else if preferredLanguage.hasPrefix("vi") {
        languageCode = "vi-vn"
    } else if preferredLanguage.hasPrefix("id") {
        languageCode = "id-id"
    } else {
        // Default to English US for unsupported languages
        languageCode = "en-us"
    }

    // Construct the full URL
    let urlString = "https://support.apple.com/\(languageCode)/\(path)"
    return URL(string: urlString) ?? URL(string: "https://support.apple.com/\(path)")!
}

func getLocalizedAppleLegalURL(path: String) -> URL {
    // Get the device's region
    let regionCode = Locale.current.region?.identifier.lowercased() ?? "us"

    // Apple legal URLs use region codes (e.g., /us/, /ca/, /jp/)
    let urlString = "https://www.apple.com/\(regionCode)/\(path)"

    // Fallback to default URL if construction fails
    return URL(string: urlString) ?? URL(string: "https://www.apple.com/\(path)")!
}

// MARK: - Global Widget Face Management
func getActiveWidgetFace() -> String {
    let defaults = UserDefaults(suiteName: "group.salarycounter")
    return defaults?.string(forKey: "activeWidgetFace") ?? "Progress Ring"
}

func setActiveWidgetFace(_ faceName: String) {
    let defaults = UserDefaults(suiteName: "group.salarycounter")
    defaults?.set(faceName, forKey: "activeWidgetFace")
    WidgetCenter.shared.reloadAllTimelines()
}

// MARK: - Custom Text Field
struct CustomTextField: View {
    @Binding var text: String
    var placeholder: String
    var icon: String? // Optional: Use an icon or symbol
    var borderColor: Color = .primary.opacity(0.2)
    var cornerRadius: CGFloat = 16.0
    var keyboardType: UIKeyboardType = .default
    var textSize: CGFloat = 18.0 // New: Text size for input
    var height: CGFloat = 32.0 // New: Height of the TextField
//
//    #if DEBUG
//    @ObserveInjection var forceRedraw
//    #endif

    var body: some View {
        HStack {
            // Optional icon in front of the text field
            if let icon = icon {
                Image(systemName: icon)
                    .foregroundColor(.gray)
            }

            // TextField with customizable text size and height
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .font(.system(size: textSize)) // Set text size
                //.padding(.vertical, (height - textSize) / 2) // Adjust vertical padding to match height
                .padding(.horizontal)
                .cornerRadius(cornerRadius)
                //.frame(height: height) // Set custom height
        }
        .padding(8)
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(borderColor, lineWidth: 1)
        )
//        .enableInjection()
    }
}


// Source - https://stackoverflow.com/a/77735876
// Posted by Mojtaba Hosseini
// Retrieved 2026-02-26, License - CC BY-SA 4.0

extension View {
    func apply<V: View>(@ViewBuilder _ block: (Self) -> V) -> V { block(self) }
}

