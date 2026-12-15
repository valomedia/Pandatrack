//
//  Date+startOfThisMonth.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfThisMonth

    /// The start of the month containing now in `Calendar.current` and its time zone.
    ///
    /// Reconstructs the date from the current year and month components.
    /// Traps if the calendar cannot produce the date.
    ///
    static var startOfThisMonth: Date {
        Calendar.current.dateComponents([.calendar, .year, .month], from: Date()).date!
    }

}
