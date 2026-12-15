//
//  FetchRequest+init.swift
//  Chronos
//

import Foundation
import SwiftUI
import CoreData


// MARK: FetchRequest

extension FetchRequest where Result: NSManagedObject {

    /// Creates a managed-object fetch without sort descriptors and with optional filtering and animation.
    ///
    /// Result ordering is unspecified; a `nil` predicate fetches all matching entity instances.
    public init(predicate: NSPredicate? = nil, animation: Animation? = nil) {
        self.init(sortDescriptors: [], predicate: predicate, animation: animation)
    }

}
