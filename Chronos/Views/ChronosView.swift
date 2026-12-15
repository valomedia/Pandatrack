//
//  ChronosView.swift
//  Chronos
//

import Foundation
import SwiftUI
import CoreData


// MARK: ContentView

/// Hosts the app with shared persistence, timer, undo, and error-presentation state.
///
/// Saves through the environment when the scene becomes inactive.
struct ChronosView: View {

    // MARK: - Life cycle methods

    /// Creates the root view and globally hides UIKit's tab bar for the custom tab bar.
    init() {
        UITabBar.appearance().isHidden = true
    }

    // MARK: - Properties

    var body: some View {
        ContentView()
                .sheet(item: $env.errorWrapper) { wrapper in ErrorView(errorWrapper: wrapper) }
                .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
                .environmentObject(env)
                .environmentObject(entryTimer)
                .onAppear { PersistenceController.shared.container.viewContext.undoManager = env.undoManager }
                .onChange(of: phase) { phase in
                    if phase == .inactive { env.save() }
                }
    }

    @Environment(\.scenePhase)
    private var phase

    @StateObject private var env = ChronosEnvironment(PersistenceController.shared.container.viewContext)
    @StateObject private var entryTimer = EntryTimer(PersistenceController.shared.container.viewContext)

}

// MARK: ChronosView_Previews

class ChronosView_Previews: PreviewProvider {

    // MARK: - Static properties

    static var previews: some View { ChronosView() }

    // MARK: - Methods

    #if DEBUG
    @objc class func injected() {
        let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        windowScene?.windows.first?.rootViewController =
                UIHostingController(rootView: ChronosView_Previews.previews)
    }
    #endif

}
