//
//  Date+endOfLastYear.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfLastYear

    /// One second before `startOfThisYear`, used as the previous year's inclusive end.
    ///
    /// Uses `Calendar.current` through the start boundary and excludes the final fractional second.
    ///
    static var endOfLastYear: Date {
        .startOfThisYear - 1
    }

}
