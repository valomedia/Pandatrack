//
//  Date+endOfLastMonth.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfLastMonth

    /// One second before the current month begins in the current calendar.
    static var endOfLastMonth: Date {
        .startOfThisMonth - 1
    }

}
