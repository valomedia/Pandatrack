//
//  Date+today.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + today

    /// An alias for `startOfToday`, not the current time of day.
    ///
    /// Uses `Calendar.current` and its time zone.
    ///
    static var today: Date {
        .startOfToday
    }

}
