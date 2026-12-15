//
//  NSManagedObject+Identifiable.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: NSManagedObject

extension NSManagedObject: @retroactive Identifiable {

    // MARK: + Identifiable

    /// Uses Core Data identity for SwiftUI, which can change when a temporary ID becomes permanent.
    public var id: NSManagedObjectID {
        objectID
    }

}
