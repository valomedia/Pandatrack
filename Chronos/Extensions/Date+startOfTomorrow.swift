//
//  Date+startOfTomorrow.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfTomorrow

    /// The date one calendar day after `startOfToday` in `Calendar.current`.
    ///
    /// Uses calendar arithmetic rather than adding 24 hours.
    /// Traps if the calendar cannot produce the date.
    ///
    static var startOfTomorrow: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: Date.startOfToday)!
    }

}
