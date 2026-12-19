//
//  Persistence.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: PersistenceController

/// Owns the Chronos Core Data container and selects the shared application store.
struct PersistenceController {

    // MARK: - Static properties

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

    /// The persistent store for UI tests, or the preview store when available for other launches.
    ///
    /// Preview data is available only in debug simulator builds.
    /// All other launches use the persistent store.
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

    /// The loaded Chronos container whose view context automatically merges parent changes.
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
