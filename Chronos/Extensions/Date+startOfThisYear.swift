//
//  Date+startOfThisYear.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfThisYear

    /// The beginning of the year containing the current time in the current calendar.
    static var startOfThisYear: Date {
        Calendar.current.dateComponents([.calendar, .year], from: Date()).date!
    }

}
