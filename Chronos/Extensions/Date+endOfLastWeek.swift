//
//  Date+endOfLastWeek.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfLastWeek

    /// One second before `startOfThisWeek`, used as the previous week's inclusive end.
    ///
    /// Uses `Calendar.current` through the start boundary and excludes the final fractional second.
    ///
    static var endOfLastWeek: Date {
        .startOfThisWeek - 1
    }

}
