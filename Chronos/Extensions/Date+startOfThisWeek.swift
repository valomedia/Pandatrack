//
//  Date+startOfThisWeek.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfThisWeek

    /// The start of the week containing now in `Calendar.current` and its time zone.
    ///
    /// Uses the week-counting year and week number, respecting the calendar's first weekday and week rules.
    /// Traps if the calendar cannot produce the date.
    ///
    static var startOfThisWeek: Date {
        Calendar.current.dateComponents([.calendar, .yearForWeekOfYear, .weekOfYear], from: Date()).date!
    }

}
