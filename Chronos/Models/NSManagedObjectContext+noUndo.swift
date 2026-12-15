//
//  NSManagedObjectContext+noUndo.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: NSManagedObjectContext

extension NSManagedObjectContext {

    // MARK: + noUndo

    /// Runs a closure without registering its context changes for undo, returning its result.
    ///
    /// Pending changes are processed before disabling registration and before restoring it.
    /// Thrown errors propagate after registration is restored; changes are not rolled back.
    /// Call on the context's queue, as with other context operations.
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
