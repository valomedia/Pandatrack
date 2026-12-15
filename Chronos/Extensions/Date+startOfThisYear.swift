//
//  Date+startOfThisYear.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfThisYear

    /// The start of the year containing now in `Calendar.current` and its time zone.
    ///
    /// Reconstructs the date from the current year component, not the week-counting year.
    /// Traps if the calendar cannot produce the date.
    ///
    static var startOfThisYear: Date {
        Calendar.current.dateComponents([.calendar, .year], from: Date()).date!
    }

}
