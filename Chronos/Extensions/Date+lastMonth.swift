//
//  Date+lastMonth.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + lastMonth

    /// An alias for `startOfLastMonth`, the previous month's start in `Calendar.current`.
    ///
    static var lastMonth: Date {
        .startOfLastMonth
    }

}
