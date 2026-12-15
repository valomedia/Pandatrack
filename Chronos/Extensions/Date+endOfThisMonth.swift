//
//  Date+endOfThisMonth.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfThisMonth

    /// One second before `startOfNextMonth`, used as the current month's inclusive end.
    ///
    /// Uses `Calendar.current` through the start boundary and excludes the final fractional second.
    ///
    static var endOfThisMonth: Date {
        .startOfNextMonth - 1
    }

}
