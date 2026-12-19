//
//  FetchRequest+init.swift
//  Chronos
//

import Foundation
import SwiftUI
import CoreData


// MARK: FetchRequest

extension FetchRequest where Result: NSManagedObject {

    /// Creates a managed-object fetch without sort descriptors.
    ///
    /// - Parameters:
    ///   - predicate: An optional filter; `nil` fetches all matching entity instances.
    ///   - animation: The animation used when fetched results change.
    public init(predicate: NSPredicate? = nil, animation: Animation? = nil) {
        self.init(sortDescriptors: [], predicate: predicate, animation: animation)
    }

}
