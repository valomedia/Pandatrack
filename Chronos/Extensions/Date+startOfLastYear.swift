//
//  Date+startOfLastYear.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfLastYear

    /// The start of the previous year, calculated by subtracting one calendar year from this year's start.
    static var startOfLastYear: Date {
        Calendar.current.date(byAdding: .year, value: -1, to: Date.startOfThisYear)!
    }

}
