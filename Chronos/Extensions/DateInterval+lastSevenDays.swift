//
//  DateInterval+lastSevenDays.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + lastSevenDays

    /// The seven calendar days before today, ending one second before today begins.
    ///
    /// Uses the current calendar and excludes today.
    static var lastSevenDays: DateInterval {
        DateInterval(start: Calendar.current.date(byAdding: .day, value: -7, to: .startOfToday)!, end: .endOfYesterday)
    }

}
