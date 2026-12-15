//
//  Builder.swift
//  Chronos
//

import Foundation


// MARK: Builder

/// Collects expressions of a single type into an array in declaration order.
@resultBuilder struct Builder<Result> {

    // MARK: - Static methods

    /// Produces an empty array when the builder contains no expressions.
    static func buildBlock() -> [Result] {
        []
    }

    /// Returns all expressions in declaration order, including duplicates.
    static func buildBlock(_ components: Result...) -> [Result] {
        components
    }

}
