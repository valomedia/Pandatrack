//
//  Builder.swift
//  Chronos
//

import Foundation


// MARK: Builder

/// Collects expressions of any one type into an array in declaration order.
@resultBuilder struct Builder<Result> {

    // MARK: - Static methods

    /// Produces an empty array for a block with no expressions.
    static func buildBlock() -> [Result] {
        []
    }

    /// Returns the block's expressions in order, retaining duplicates.
    static func buildBlock(_ components: Result...) -> [Result] {
        components
    }

}
