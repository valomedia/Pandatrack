//
//  NSFetchRequest+init.swift
//  Chronos
//

import Foundation
import CoreData

// MARK: NSFetchRequest

extension NSFetchRequest {

    // MARK: + init

    /// Creates a fetch request with an optional entity name and filter.
    ///
    /// If no entity name is supplied, the caller must configure an entity before executing it.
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
