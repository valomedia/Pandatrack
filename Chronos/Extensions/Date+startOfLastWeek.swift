//
//  Date+startOfLastWeek.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfLastWeek

    /// The start of the previous week in `Calendar.current`, relative to now.
    ///
    /// Subtracts one calendar week from `startOfThisWeek`, respecting the calendar's week rules.
    /// Traps if the calendar cannot produce the date.
    ///
    static var startOfLastWeek: Date {
        Calendar.current.date(byAdding: .weekOfYear, value: -1, to: Date.startOfThisWeek)!
    }

}
