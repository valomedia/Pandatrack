//
//  DateInterval+lastMonth.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + lastMonth

    /// The previous calendar month, ending one second before the current month begins.
    ///
    /// Boundaries use the current calendar and time zone.
    static var lastMonth: DateInterval {
        DateInterval(start: .startOfLastMonth, end: .endOfLastMonth)
    }

}
