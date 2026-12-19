//
//  Date+endOfThisYear.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfThisYear

    /// One second before the next year begins in the current calendar.
    static var endOfThisYear: Date {
        .startOfNextYear - 1
    }

}
