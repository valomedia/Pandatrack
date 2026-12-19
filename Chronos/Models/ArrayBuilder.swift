//
//  ArrayBuilder.swift
//  Chronos
//

import Foundation


// MARK: SetBuilder

/// Collects hashable expressions into an array, preserving order and duplicates.
@resultBuilder struct ArrayBuilder<Result> where Result: Hashable {

    // MARK: - Static methods

    /// Produces an empty array for a block with no expressions.
    static func buildBlock() -> [Result] {
        []
    }

    /// Returns the block's expressions in their original order.
    static func buildBlock(_ components: Result...) -> [Result] {
        components
    }

}
