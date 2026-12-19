//
//  NSManagedObjectContext+noUndo.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: NSManagedObjectContext

/// Helpers for performing managed-object changes without registering undo operations.
extension NSManagedObjectContext {

    // MARK: + noUndo

    /// Runs a closure with undo registration disabled and returns its result.
    ///
    /// Pending changes are processed before disabling registration and before restoring it,
    /// even when the closure throws.
    /// Call this on the context's queue; it neither schedules work nor saves the context.
    /// - Throws: Any error thrown by the closure.
    @discardableResult func noUndo<T>(_ cb: () throws -> T) rethrows -> T {
        // Pause undo management.
        processPendingChanges()
        undoManager?.disableUndoRegistration()
        defer {
            processPendingChanges()
            undoManager?.enableUndoRegistration()
        }

        // Execute callback.
        return try cb()
    }

}
