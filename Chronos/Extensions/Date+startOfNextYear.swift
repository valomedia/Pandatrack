//
//  Date+startOfNextYear.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfNextYear

    /// The start of the next year in `Calendar.current`, relative to now.
    ///
    /// Adds one calendar year to `startOfThisYear`, not a fixed number of days.
    /// Traps if the calendar cannot produce the date.
    ///
    static var startOfNextYear: Date {
        Calendar.current.date(byAdding: .year, value: 1, to: Date.startOfThisYear)!
    }

}
