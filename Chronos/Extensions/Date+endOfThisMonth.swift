//
//  Date+endOfThisMonth.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfThisMonth

    /// One second before the next month begins in the current calendar.
    static var endOfThisMonth: Date {
        .startOfNextMonth - 1
    }

}
