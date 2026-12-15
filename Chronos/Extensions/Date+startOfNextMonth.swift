//
//  Date+startOfNextMonth.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfNextMonth

    /// The start of the next month in `Calendar.current`, relative to now.
    ///
    /// Adds one calendar month to `startOfThisMonth`, not a fixed number of seconds.
    /// Traps if the calendar cannot produce the date.
    ///
    static var startOfNextMonth: Date {
        Calendar.current.date(byAdding: .month, value: 1, to: Date.startOfThisMonth)!
    }

}
