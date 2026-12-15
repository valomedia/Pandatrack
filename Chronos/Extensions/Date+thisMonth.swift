//
//  Date+thisMonth.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + thisMonth

    /// An alias for `startOfThisMonth`, the current month's start in `Calendar.current`.
    ///
    static var thisMonth: Date {
        .startOfThisMonth
    }

}
