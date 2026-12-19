//
//  Date+endOfLastYear.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfLastYear

    /// One second before the current year begins in the current calendar.
    static var endOfLastYear: Date {
        .startOfThisYear - 1
    }

}
