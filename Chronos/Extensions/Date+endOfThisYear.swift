//
//  Date+endOfThisYear.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfThisYear

    /// One second before `startOfNextYear`, used as the current year's inclusive end.
    ///
    /// Uses `Calendar.current` through the start boundary and excludes the final fractional second.
    ///
    static var endOfThisYear: Date {
        .startOfNextYear - 1
    }

}
