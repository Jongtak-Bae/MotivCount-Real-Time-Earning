//
//  InjectionHelper.swift
//  SalaryCounter
//
//  Provides hot reload support via Inject package with fallback
//

import SwiftUI

#if DEBUG && os(iOS) && targetEnvironment(simulator)
enum InjectionNext {
    static func load(from containingBundle: Bundle) {
        guard let bundleURL = containingBundle.url(forResource: "iOSInjection", withExtension: "bundle"),
              let injectionBundle = Bundle(url: bundleURL) else {
            return
        }

        // The prebuilt bundle's generic hooks can crash on newer simulator runtimes.
        setenv("INJECTION_NOGENERICS", "1", 0)
        do {
            try injectionBundle.loadAndReturnError()
            NSLog("InjectionNext loaded in %@", Bundle.main.bundleIdentifier ?? ProcessInfo.processInfo.processName)
        } catch {
            NSLog("InjectionNext could not load %@: %@", bundleURL.path, String(describing: error))
        }
    }
}
#endif

#if canImport(Inject)
// Inject package is available - import and use it
@_exported import Inject
#else
// Fallback when Inject package is not available
// These are no-ops that allow code to compile

#if DEBUG
@propertyWrapper
public struct ObserveInjection {
    public init() {}
    public var wrappedValue: Int {
        get { 0 }
        set { }
    }
}
#else
@propertyWrapper
public struct ObserveInjection {
    public init() {}
    public var wrappedValue: Int {
        get { 0 }
        set { }
    }
}
#endif

public extension View {
    @inline(__always)
    func enableInjection() -> some View {
        return self
    }
}
#endif
