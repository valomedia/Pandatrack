//
//  DateInterval+thirtyDays.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + thirtyDays

    /// The thirty calendar days including today, ending one second before tomorrow begins.
    ///
    /// Starts twenty-nine days before today in the current calendar and is not capped at the current time.
    static var thirtyDays: DateInterval {
        DateInterval(start: Calendar.current.date(byAdding: .day, value: -30, to: .tomorrow)!, end: .endOfToday)
    }

}
