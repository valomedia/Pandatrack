//
//  DateInterval+sevenDays.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + sevenDays

    /// The seven-calendar-day interval including today, ending one second before tomorrow's start.
    ///
    /// Starts seven calendar days before `Date.tomorrow`, rather than seven days before now.
    /// Uses `Calendar.current` and includes the rest of today, not just time already elapsed.
    /// Traps if the calendar cannot compute the starting date.
    ///
    static var sevenDays: DateInterval {
        DateInterval(start: Calendar.current.date(byAdding: .day, value: -7, to: .tomorrow)!, end: .endOfToday)
    }

}
