//
//  Sequence+sum.swift
//  Chronos
//

import Foundation


// MARK: Sequence

extension Sequence where Element: AdditiveArithmetic {

    // MARK: + sum

    /// Adds all elements starting from the additive identity.
    ///
    /// - Returns: The sum, or `.zero` when the sequence is empty.
    ///
    func sum() -> Element {
        reduce(.zero, +)
    }

}
