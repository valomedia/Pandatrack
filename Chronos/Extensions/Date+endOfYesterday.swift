//
//  Date+endOfYesterday.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfYesterday

    /// One second before `startOfToday`, used as yesterday's inclusive end.
    ///
    /// Uses `Calendar.current` through the start boundary and excludes the final fractional second.
    ///
    static var endOfYesterday: Date {
        .startOfToday - 1
    }

}
