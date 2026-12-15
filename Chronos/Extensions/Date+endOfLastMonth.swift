//
//  Date+endOfLastMonth.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfLastMonth

    /// One second before `startOfThisMonth`, used as the previous month's inclusive end.
    ///
    /// Uses `Calendar.current` through the start boundary and excludes the final fractional second.
    ///
    static var endOfLastMonth: Date {
        .startOfThisMonth - 1
    }

}
