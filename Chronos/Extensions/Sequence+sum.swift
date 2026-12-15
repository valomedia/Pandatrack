//
//  Sequence+sum.swift
//  Chronos
//

import Foundation


// MARK: Sequence

extension Sequence where Element: AdditiveArithmetic {

    // MARK: + sum

    /// Adds the sequence's elements in iteration order, starting from `.zero`.
    ///
    /// - Returns: The sum of the sequence, or `.zero` when it is empty.
    ///
    func sum() -> Element {
        reduce(.zero, +)
    }

}
