//
//  Date+subtractionOperator.swift
//  Chronos
//

import Foundation


// MARK: Date

extension Date {

    // MARK: + subtractionOperator

    /// Returns the duration in seconds from `rhs` to `lhs` as a nonnegative date interval.
    ///
    /// - Precondition: `lhs` must not precede `rhs`, as required by `DateInterval(start:end:)`.
    ///   This operator is not a signed time difference.
    ///
    static func -(lhs: Date, rhs: Date) -> TimeInterval {
        DateInterval(start: rhs, end: lhs).duration
    }

}
