//
//  Date+startOfLastWeek.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfLastWeek

    /// The start of the previous week, calculated using the current calendar's week rules.
    static var startOfLastWeek: Date {
        Calendar.current.date(byAdding: .weekOfYear, value: -1, to: Date.startOfThisWeek)!
    }

}
