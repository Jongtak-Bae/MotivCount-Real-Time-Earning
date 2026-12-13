//
//  ReviewRequestManager.swift
//  SalaryCounter
//
//  Created by Claude on 2026-02-20.
//

import StoreKit
import UIKit

class ReviewRequestManager {
    static let shared = ReviewRequestManager()
    private init() {}

    private let defaults = UserDefaults(suiteName: "group.salarycounter")

    // UserDefaults keys
    private let firstLaunchDateKey = "firstLaunchDate"
    private let appLaunchCountKey = "appLaunchCount"
    private let widgetAddedCountKey = "widgetAddedCount"
    private let lastReviewPromptDateKey = "lastReviewPromptDate"
    private let reviewPromptShownCountKey = "reviewPromptShownCount"

    // Eligibility thresholds (extended usage)
    private let minimumLaunchCount = 10
    private let minimumWidgetCount = 3
    private let minimumDaysSinceInstall = 14
    private let minimumDaysBetweenPrompts = 120
    private let maximumPromptsPerYear = 3

    // MARK: - Public Methods

    /// Main entry point - checks eligibility and shows review prompt if criteria met
    func checkAndPromptReview(in windowScene: UIWindowScene) {
        guard shouldShowReview() else { return }
        requestReview(in: windowScene)
        recordReviewShown()
    }

    /// Called when user adds a widget to their collection
    func recordWidgetAdded() {
        let count = defaults?.integer(forKey: widgetAddedCountKey) ?? 0
        defaults?.set(count + 1, forKey: widgetAddedCountKey)

        #if DEBUG
        print("ReviewRequestManager - Widget added, count: \(count + 1)")
        #endif
    }

    /// Initialize tracking on app launch
    func recordAppLaunch() {
        // Set first launch date if not already set (one-time only)
        if defaults?.object(forKey: firstLaunchDateKey) == nil {
            defaults?.set(Date(), forKey: firstLaunchDateKey)
            #if DEBUG
            print("ReviewRequestManager - First launch date set")
            #endif
        }

        // Increment launch count
        let count = defaults?.integer(forKey: appLaunchCountKey) ?? 0
        defaults?.set(count + 1, forKey: appLaunchCountKey)

        #if DEBUG
        print("ReviewRequestManager - App launch count: \(count + 1)")
        #endif
    }

    // MARK: - Private Methods

    /// Checks if all eligibility criteria are met
    private func shouldShowReview() -> Bool {
        guard let defaults = defaults else { return false }

        // Get current values
        let launchCount = defaults.integer(forKey: appLaunchCountKey)
        let widgetCount = defaults.integer(forKey: widgetAddedCountKey)
        let promptCount = defaults.integer(forKey: reviewPromptShownCountKey)

        // Check launch count
        guard launchCount >= minimumLaunchCount else {
            #if DEBUG
            print("ReviewRequestManager - Launch count not met: \(launchCount)/\(minimumLaunchCount)")
            #endif
            return false
        }

        // Check widget count
        guard widgetCount >= minimumWidgetCount else {
            #if DEBUG
            print("ReviewRequestManager - Widget count not met: \(widgetCount)/\(minimumWidgetCount)")
            #endif
            return false
        }

        // Check days since install
        if let firstLaunchDate = defaults.object(forKey: firstLaunchDateKey) as? Date {
            let daysSinceInstall = Calendar.current.dateComponents([.day], from: firstLaunchDate, to: Date()).day ?? 0
            guard daysSinceInstall >= minimumDaysSinceInstall else {
                #if DEBUG
                print("ReviewRequestManager - Days since install not met: \(daysSinceInstall)/\(minimumDaysSinceInstall)")
                #endif
                return false
            }
        } else {
            // No first launch date recorded yet
            return false
        }

        // Check if we've shown too many prompts this year
        if let lastPromptDate = defaults.object(forKey: lastReviewPromptDateKey) as? Date {
            let daysSinceLastPrompt = Calendar.current.dateComponents([.day], from: lastPromptDate, to: Date()).day ?? 0

            // Check cooldown period
            guard daysSinceLastPrompt >= minimumDaysBetweenPrompts else {
                #if DEBUG
                print("ReviewRequestManager - Cooldown period not met: \(daysSinceLastPrompt)/\(minimumDaysBetweenPrompts) days")
                #endif
                return false
            }

            // Reset prompt count if more than a year has passed
            if daysSinceLastPrompt >= 365 {
                defaults.set(0, forKey: reviewPromptShownCountKey)
            }
        }

        // Check maximum prompts per year
        guard promptCount < maximumPromptsPerYear else {
            #if DEBUG
            print("ReviewRequestManager - Maximum prompts reached: \(promptCount)/\(maximumPromptsPerYear)")
            #endif
            return false
        }

        #if DEBUG
        print("ReviewRequestManager - All criteria met! Showing review prompt")
        print("  Launches: \(launchCount), Widgets: \(widgetCount), Prompts shown: \(promptCount)")
        #endif

        return true
    }

    /// Request review using StoreKit
    private func requestReview(in windowScene: UIWindowScene) {
        if #available(iOS 14.0, *) {
            SKStoreReviewController.requestReview(in: windowScene)
        } else {
            SKStoreReviewController.requestReview()
        }
    }

    /// Record that a review prompt was shown
    private func recordReviewShown() {
        guard let defaults = defaults else { return }

        defaults.set(Date(), forKey: lastReviewPromptDateKey)

        let count = defaults.integer(forKey: reviewPromptShownCountKey)
        defaults.set(count + 1, forKey: reviewPromptShownCountKey)

        #if DEBUG
        print("ReviewRequestManager - Review prompt shown and recorded")
        #endif
    }
}
