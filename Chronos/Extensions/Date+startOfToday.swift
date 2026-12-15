//
//  Date+startOfToday.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfToday

    /// The first instant of today in `Calendar.current` and its time zone.
    ///
    /// Uses the calendar's start-of-day calculation rather than assuming local midnight exists.
    ///
    static var startOfToday: Date {
        Calendar.current.startOfDay(for: Date())
    }

}
