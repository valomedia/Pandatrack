//
//  SetBuilder.swift
//  Chronos
//

import Foundation


// MARK: SetBuilder

/// Collects hashable expressions into an unordered set of unique values.
@resultBuilder struct SetBuilder<Result> where Result: Hashable {

    // MARK: - Static methods

    /// Produces an empty set for a block with no expressions.
    static func buildBlock() -> Set<Result> {
        Set<Result>()
    }

    /// Combines the block's expressions, discarding duplicates and ordering.
    static func buildBlock(_ components: Result...) -> Set<Result> {
        Set(components)
    }

}
