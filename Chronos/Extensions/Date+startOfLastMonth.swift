//
//  Date+startOfLastMonth.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfLastMonth

    /// The start of the previous month, calculated by subtracting one calendar month from this month's start.
    static var startOfLastMonth: Date {
        Calendar.current.date(byAdding: .month, value: -1, to: Date.startOfThisMonth)!
    }

}
