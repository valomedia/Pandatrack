//
//  NSFetchRequest+init.swift
//  Chronos
//

import Foundation
import CoreData

// MARK: NSFetchRequest

extension NSFetchRequest {

    // MARK: + init

    /// Creates a fetch request with an optional entity name and predicate.
    ///
    /// If `entityName` is `nil`, the request has no entity configured;
    /// callers must configure one before executing it.
    @objc
    convenience init(entityName: String? = nil, predicate: NSPredicate? = nil) {
        if let entityName = entityName {
            self.init(entityName: entityName)
        } else {
            self.init()
        }
        if let predicate = predicate {
            self.predicate = predicate
        }
    }

}
