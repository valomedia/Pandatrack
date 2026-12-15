//
//  OrderedSetBuilder.swift
//  Chronos
//

import Foundation
import OrderedCollections


// MARK: OrderedSetBuilder

/// Collects unique expressions while preserving the order of their first occurrence.
@resultBuilder struct OrderedSetBuilder<Result> where Result: Hashable {

    // MARK: - Static methods

    /// Produces an empty ordered set when the builder contains no expressions.
    static func buildBlock() -> OrderedSet<Result> {
        OrderedSet<Result>()
    }

    /// Removes duplicate expressions without reordering the remaining values.
    static func buildBlock(_ components: Result...) -> OrderedSet<Result> {
        OrderedSet(components)
    }

}
