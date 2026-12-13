//
//  SalaryCounterApp.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-07-24.
//

import SwiftUI
import UIKit
import StoreKit
import WidgetKit

// import BackgroundTasks  // Live Activity - Commented out

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // Firebase removed - no longer needed

        // Check entitlements at launch (Apple best practice)
        // Catches offer codes redeemed outside the app while it was closed.
        // Note: Transaction.updates is handled by StoreManager only (one listener allowed).
        Task { await checkCurrentEntitlements() }

        // Initialize review request tracking
        ReviewRequestManager.shared.recordAppLaunch()

        #if DEBUG && os(iOS) && targetEnvironment(simulator)
        InjectionNext.load(from: .main)
        #endif

        // Live Activity background task - Commented out
        // BGTaskScheduler.shared.register(
        //     forTaskWithIdentifier: "com.salarycounter.refresh",
        //     using: nil
        // ) { task in
        //     self.handleBackgroundRefresh(task: task as! BGAppRefreshTask)
        // }

        return true
    }

    // MARK: - Entitlement Check (at launch, before StoreManager exists)

    private func checkCurrentEntitlements() async {
        var found = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == "com.jeongpei.motivcount.motivcountplus",
               transaction.revocationDate == nil {
                found = true
            }
        }
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        if found {
            if defaults?.bool(forKey: "hasPremiumAccess") != true {
                defaults?.set(true, forKey: "hasPremiumAccess")
                await MainActor.run {
                    WidgetCenter.shared.reloadAllTimelines()
                }
                print("AppDelegate: Entitlement found, premium access granted.")
            }
        } else {
            if defaults?.bool(forKey: "hasPremiumAccess") == true {
                defaults?.set(false, forKey: "hasPremiumAccess")
                await MainActor.run {
                    WidgetCenter.shared.reloadAllTimelines()
                }
                print("AppDelegate: No valid entitlement, premium access revoked.")
            }
        }
    }

    // Live Activity background methods - Commented out
    // func applicationDidEnterBackground(_ application: UIApplication) {
    //     scheduleBackgroundRefresh()
    // }
    //
    // private func scheduleBackgroundRefresh() {
    //     let request = BGAppRefreshTaskRequest(identifier: "com.salarycounter.refresh")
    //     request.earliestBeginDate = Calendar.current.date(
    //         byAdding: .hour,
    //         value: 4,
    //         to: Date()
    //     )
    //     try? BGTaskScheduler.shared.submit(request)
    // }
    //
    // private func handleBackgroundRefresh(task: BGAppRefreshTask) {
    //     scheduleBackgroundRefresh()
    //     task.setTaskCompleted(success: true)
    // }
}

@main
struct SalaryCounterApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    // @Environment(\.scenePhase) private var scenePhase  // Live Activity - Commented out
    // @StateObject private var timerManager = LiveActivityTimerManager()  // Live Activity - Commented out

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    print("Received URL: \(url)")
                }
        }
        // Live Activity timer - Commented out
        // .onChange(of: scenePhase) { oldPhase, newPhase in
        //     switch newPhase {
        //     case .active:
        //         timerManager.startTimer()
        //     case .background, .inactive:
        //         timerManager.stopTimer()
        //     @unknown default:
        //         break
        //     }
        // }
    }
}

// Live Activity timer manager - Commented out
// @MainActor
// class LiveActivityTimerManager: ObservableObject {
//     private var timer: Timer?
//
//     func startTimer() {
//         stopTimer()
//         Task {
//             await LiveActivityManager.shared.updateLiveActivity()
//         }
//         timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
//             Task {
//                 await LiveActivityManager.shared.updateLiveActivity()
//             }
//         }
//     }
//
//     func stopTimer() {
//         timer?.invalidate()
//         timer = nil
//     }
// }


// Hot reload support is provided by InjectionHelper.swift
