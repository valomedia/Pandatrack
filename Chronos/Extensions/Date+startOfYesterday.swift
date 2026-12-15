//
//  Date+startOfYesterday.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfYesterday

    /// The date one calendar day before `startOfToday` in `Calendar.current`.
    ///
    /// Uses calendar arithmetic rather than subtracting 24 hours.
    /// Traps if the calendar cannot produce the date.
    ///
    static var startOfYesterday: Date {
        Calendar.current.date(byAdding: .day, value: -1, to: Date.startOfToday)!
    }

}
