//
//  DateInterval+thirtyDays.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + thirtyDays

    /// The thirty-calendar-day interval including today, ending one second before tomorrow's start.
    ///
    /// Starts thirty calendar days before `Date.tomorrow`, rather than thirty days before now.
    /// Uses `Calendar.current` and includes the rest of today, not just time already elapsed.
    /// Traps if the calendar cannot compute the starting date.
    ///
    static var thirtyDays: DateInterval {
        DateInterval(start: Calendar.current.date(byAdding: .day, value: -30, to: .tomorrow)!, end: .endOfToday)
    }

}
