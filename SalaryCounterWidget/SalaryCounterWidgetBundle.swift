//
//  SalaryCounterWidgetBundle.swift
//  SalaryCounterWidget
//
//  Created by Jeong on 2024-07-29.
//

import WidgetKit
import SwiftUI

@main
struct SalaryCounterWidgetBundle: WidgetBundle {
    init() {
        #if DEBUG && os(iOS) && targetEnvironment(simulator)
        // Xcode installs the widget under MotivCount.app/PlugIns.
        let appURL = Bundle.main.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
        if let appBundle = Bundle(url: appURL) {
            InjectionNext.load(from: appBundle)
        }
        #endif
    }

    var body: some Widget {
        SalaryCounterWidget()
        LockScreenWidget()
        // SalaryCounterWidgetLiveActivity()  // Commented out - not configured
    }
}
