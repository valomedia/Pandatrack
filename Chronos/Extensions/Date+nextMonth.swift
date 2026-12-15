//
//  Date+nextMonth.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + nextMonth

    /// An alias for `startOfNextMonth`, the next month's start in `Calendar.current`.
    ///
    static var nextMonth: Date {
        .startOfNextMonth
    }

}
