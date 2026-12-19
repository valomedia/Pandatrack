//
//  OrderedSetBuilder.swift
//  Chronos
//

import Foundation
import OrderedCollections


// MARK: OrderedSetBuilder

/// Collects unique hashable expressions in the order of their first occurrence.
@resultBuilder struct OrderedSetBuilder<Result> where Result: Hashable {

    // MARK: - Static methods

    /// Produces an empty ordered set for a block with no expressions.
    static func buildBlock() -> OrderedSet<Result> {
        OrderedSet<Result>()
    }

    /// Removes duplicate expressions while preserving first-occurrence order.
    static func buildBlock(_ components: Result...) -> OrderedSet<Result> {
        OrderedSet(components)
    }

}
