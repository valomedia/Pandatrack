//
//  Date+startOfNextWeek.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfNextWeek

    /// The start of the next week, calculated using the current calendar's week rules.
    static var startOfNextWeek: Date {
        Calendar.current.date(byAdding: .weekOfYear, value: 1, to: Date.startOfThisWeek)!
    }

}
