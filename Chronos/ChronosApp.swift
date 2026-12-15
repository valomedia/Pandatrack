//
//  ChronosApp.swift
//  Chronos
//

import Foundation
import CoreData
import SwiftUI


// MARK: ChronosApp

/// The SwiftUI app entry point that exposes bundle metadata in Settings.
///
/// Debug simulator builds select the preview wrapper around `ChronosView`;
/// other builds select `ChronosView` directly.
/// Shared persistence uses sample data on debug simulators unless `--ui-testing` selects the persistent store.
///
@main
struct ChronosApp: App {

    // MARK: - Life cycle methods

    /// Loads optional debug injection support and copies bundle identity and version values into Settings.
    ///
    /// Requires the display name, identifier, short version, and build number to be strings in the app bundle.
    ///
    init() {
        #if DEBUG
        var injectionBundlePath = "/Applications/InjectionIII.app/Contents/Resources"
        #if targetEnvironment(macCatalyst)
        injectionBundlePath = "\(injectionBundlePath)/macOSInjection.bundle"
        #elseif os(iOS)
        injectionBundlePath = "\(injectionBundlePath)/iOSInjection.bundle"
        #endif
        Bundle(path: injectionBundlePath)?.load()
        #endif

        Settings.namePreference = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as! String
        Settings.identifierPreference = Bundle.main.object(forInfoDictionaryKey: "CFBundleIdentifier") as! String
        Settings.versionPreference = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as! String
        Settings.buildPreference = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as! String
    }

    // MARK: - Properties

    var body: some Scene {
        WindowGroup {
            #if DEBUG && targetEnvironment(simulator)
            ChronosView_Previews.previews
            #else
            ChronosView()
            #endif
        }
    }

}
