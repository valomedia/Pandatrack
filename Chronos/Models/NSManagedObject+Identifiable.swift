//
//  NSManagedObject+Identifiable.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: NSManagedObject

/// Exposes Core Data object identity to consumers of `Identifiable`.
extension NSManagedObject: @retroactive Identifiable {

    // MARK: + Identifiable

    /// The current object ID, which may be temporary before the object is persisted.
    public var id: NSManagedObjectID {
        objectID
    }

}
