//
//  Date+startOfThisMonth.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfThisMonth

    /// The beginning of the month containing the current time in the current calendar.
    static var startOfThisMonth: Date {
        Calendar.current.dateComponents([.calendar, .year, .month], from: Date()).date!
    }

}
