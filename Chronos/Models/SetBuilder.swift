//
//  SetBuilder.swift
//  Chronos
//

import Foundation


// MARK: SetBuilder

/// Collects hashable expressions into an unordered set of unique values.
@resultBuilder struct SetBuilder<Result> where Result: Hashable {

    // MARK: - Static methods

    /// Produces an empty set when the builder contains no expressions.
    static func buildBlock() -> Set<Result> {
        Set<Result>()
    }

    /// Deduplicates the expressions using their hash and equality implementations.
    static func buildBlock(_ components: Result...) -> Set<Result> {
        Set(components)
    }

}
