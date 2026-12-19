//
//  Date+startOfNextYear.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfNextYear

    /// The start of the next year, calculated by adding one calendar year to this year's start.
    static var startOfNextYear: Date {
        Calendar.current.date(byAdding: .year, value: 1, to: Date.startOfThisYear)!
    }

}
