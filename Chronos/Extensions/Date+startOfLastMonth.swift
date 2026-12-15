//
//  Date+startOfLastMonth.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfLastMonth

    /// The start of the previous month in `Calendar.current`, relative to now.
    ///
    /// Subtracts one calendar month from `startOfThisMonth`, not a fixed number of seconds.
    /// Traps if the calendar cannot produce the date.
    ///
    static var startOfLastMonth: Date {
        Calendar.current.date(byAdding: .month, value: -1, to: Date.startOfThisMonth)!
    }

}
