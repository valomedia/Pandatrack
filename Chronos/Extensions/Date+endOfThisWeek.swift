//
//  Date+endOfThisWeek.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfThisWeek

    /// One second before `startOfNextWeek`, used as the current week's inclusive end.
    ///
    /// Uses `Calendar.current` through the start boundary and excludes the final fractional second.
    ///
    static var endOfThisWeek: Date {
        .startOfNextWeek - 1
    }

}
