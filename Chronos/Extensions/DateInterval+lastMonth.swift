//
//  DateInterval+lastMonth.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + lastMonth

    /// The previous calendar month, from its start through one second before this month's start.
    ///
    /// Uses `Calendar.current` and its time zone, not a fixed number of days.
    ///
    static var lastMonth: DateInterval {
        DateInterval(start: .startOfLastMonth, end: .endOfLastMonth)
    }

}
