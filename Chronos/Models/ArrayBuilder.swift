//
//  ArrayBuilder.swift
//  Chronos
//

import Foundation


// MARK: ArrayBuilder

/// Collects hashable expressions into an array, preserving their order and duplicates.
@resultBuilder struct ArrayBuilder<Result> where Result: Hashable {

    // MARK: - Static methods

    /// Produces an empty array when the builder contains no expressions.
    static func buildBlock() -> [Result] {
        []
    }

    /// Returns the expressions in declaration order without deduplicating them.
    static func buildBlock(_ components: Result...) -> [Result] {
        components
    }

}
