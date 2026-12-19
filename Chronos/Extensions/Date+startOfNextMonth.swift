//
//  Date+startOfNextMonth.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfNextMonth

    /// The start of the next month, calculated by adding one calendar month to this month's start.
    static var startOfNextMonth: Date {
        Calendar.current.date(byAdding: .month, value: 1, to: Date.startOfThisMonth)!
    }

}
