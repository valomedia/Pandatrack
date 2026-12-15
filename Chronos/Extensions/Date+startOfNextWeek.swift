//
//  Date+startOfNextWeek.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfNextWeek

    /// The start of the next week in `Calendar.current`, relative to now.
    ///
    /// Adds one calendar week to `startOfThisWeek`, respecting the calendar's week rules.
    /// Traps if the calendar cannot produce the date.
    ///
    static var startOfNextWeek: Date {
        Calendar.current.date(byAdding: .weekOfYear, value: 1, to: Date.startOfThisWeek)!
    }

}
