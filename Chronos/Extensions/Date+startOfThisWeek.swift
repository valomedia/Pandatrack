//
//  Date+startOfThisWeek.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfThisWeek

    /// The beginning of the week containing the current time, using the current calendar's week rules.
    static var startOfThisWeek: Date {
        Calendar.current.dateComponents([.calendar, .yearForWeekOfYear, .weekOfYear], from: Date()).date!
    }

}
