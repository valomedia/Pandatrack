//
//  DateInterval+lastThirtyDays.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + lastThirtyDays

    /// The thirty calendar days before today, ending one second before today's start.
    ///
    /// Excludes today and uses `Calendar.current` rather than a fixed duration in hours.
    /// Traps if the calendar cannot compute the starting date.
    ///
    static var lastThirtyDays: DateInterval {
        DateInterval(start: Calendar.current.date(byAdding: .day, value: -30, to: .startOfToday)!, end: .endOfYesterday)
    }

}
