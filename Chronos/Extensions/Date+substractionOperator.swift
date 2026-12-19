//
//  Date+subtractionOperator.swift
//  Chronos
//

import Foundation


// MARK: Date

extension Date {

    // MARK: + subtractionOperator

    /// Returns the duration in seconds of the interval starting at `rhs` and ending at `lhs`.
    ///
    /// - Precondition: `lhs` must not precede `rhs`, as required by `DateInterval(start:end:)`.
    static func -(lhs: Date, rhs: Date) -> TimeInterval {
        DateInterval(start: rhs, end: lhs).duration
    }

}
