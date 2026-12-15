//
//  Date+startOfLastYear.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfLastYear

    /// The start of the previous year in `Calendar.current`, relative to now.
    ///
    /// Subtracts one calendar year from `startOfThisYear`, not a fixed number of days.
    /// Traps if the calendar cannot produce the date.
    ///
    static var startOfLastYear: Date {
        Calendar.current.date(byAdding: .year, value: -1, to: Date.startOfThisYear)!
    }

}
