//
//  Date+endOfToday.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfToday

    /// One second before `startOfTomorrow`, used as today's inclusive end.
    ///
    /// Uses `Calendar.current` through the start boundary and excludes the final fractional second.
    ///
    static var endOfToday: Date {
        .startOfTomorrow - 1
    }

}
