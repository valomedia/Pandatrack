//
//  DateInterval+lastSevenDays.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + lastSevenDays

    /// The seven calendar days before today, ending one second before today's start.
    ///
    /// Excludes today and uses `Calendar.current` rather than a fixed 168-hour duration.
    /// Traps if the calendar cannot compute the starting date.
    ///
    static var lastSevenDays: DateInterval {
        DateInterval(start: Calendar.current.date(byAdding: .day, value: -7, to: .startOfToday)!, end: .endOfYesterday)
    }

}
