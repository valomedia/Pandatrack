//
//  Persistence.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: PersistenceController

/// Owns the Core Data container for persistent storage or simulator sample data.
///
struct PersistenceController {

    // MARK: - Static properties

    /// Shared sample-data store for debug simulator builds, or `nil` on other build targets.
    ///
    /// Uses `/dev/null` instead of the persistent store file.
    /// Populates projects, tags, and completed entries in dependency order, then saves them.
    /// Store-loading, sample-data, or save failures terminate the app.
    ///
    static let preview: PersistenceController? = {
        #if DEBUG && targetEnvironment(simulator)
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        do {
            // Build sample data for all entities currently in use.  Order matters here, since the sample data has
            // implicit interdependencies.  This would be inexcusable in production code, but since these code paths
            // are only reached when running in DEBUG mode on the simulator, I feel like we can get away with it.
            Project.sampleData(for: viewContext)
            Tag.sampleData(for: viewContext)
            try CompletedEntry.sampleData(for: viewContext)
            try viewContext.save()
        } catch let error as NSError {
            fatalError("Unresolved error \(error), \(error.userInfo)")
        }
        return result
        #else
        return nil
        #endif
    }()

    /// The persistent store during UI tests, otherwise the preview store when available.
    ///
    /// Outside debug simulator builds, falls back to the persistent store.
    /// UI tests are identified by the `--ui-testing` launch argument.
    ///
    static var shared: PersistenceController {
        isRunningUITests ? _shared : preview ?? _shared
    }

    private static let _shared: PersistenceController = PersistenceController()

    // MARK: - Life cycle methods

    private init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Chronos")
        if inMemory { container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null") }
        if !inMemory && Self.shouldResetPersistentStore { resetPersistentStoreFiles() }
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
    }

    // MARK: - Properties

    /// The `Chronos` model container whose view context automatically merges parent changes.
    ///
    let container: NSPersistentContainer

    private static var isRunningUITests: Bool {
        ProcessInfo.processInfo.arguments.contains("--ui-testing")
    }

    private static var shouldResetPersistentStore: Bool {
        isRunningUITests && ProcessInfo.processInfo.arguments.contains("--reset-persistent-store")
    }

    // MARK: - Methods

    private func resetPersistentStoreFiles() {
        guard let storeURL = container.persistentStoreDescriptions.first?.url else { return }

        let storeFiles = [
            storeURL,
            URL(fileURLWithPath: "\(storeURL.path)-shm"),
            URL(fileURLWithPath: "\(storeURL.path)-wal")
        ]

        for url in storeFiles {
            try? FileManager.default.removeItem(at: url)
        }
    }

}
