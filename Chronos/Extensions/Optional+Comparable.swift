//
//  Optional+Comparable.swift
//  Chronos
//

import Foundation


// MARK: Optional

/// Orders optional comparable values with `nil` before every non-`nil` value.
extension Optional: @retroactive Comparable where Wrapped: Comparable {

    // MARK: + Comparable

    /// Compares wrapped values, treating `nil` as less than any value but not less than another `nil`.
    public static func <(lhs: Optional, rhs: Optional) -> Bool {
        if let lhs = lhs {
            if let rhs = rhs {
                return lhs < rhs
            } else {
                return false
            }
        } else {
            return rhs != nil
        }
    }

}
