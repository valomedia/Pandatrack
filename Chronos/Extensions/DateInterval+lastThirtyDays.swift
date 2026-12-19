//
//  DateInterval+lastThirtyDays.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + lastThirtyDays

    /// The thirty calendar days before today, ending one second before today begins.
    ///
    /// Uses the current calendar and excludes today.
    static var lastThirtyDays: DateInterval {
        DateInterval(start: Calendar.current.date(byAdding: .day, value: -30, to: .startOfToday)!, end: .endOfYesterday)
    }

}
