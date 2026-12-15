//
//  Optional+Comparable.swift
//  Chronos
//

import Foundation


// MARK: Optional

extension Optional: @retroactive Comparable where Wrapped: Comparable {

    // MARK: + Comparable

    /// Orders `nil` before any wrapped value and otherwise compares the wrapped values.
    ///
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
