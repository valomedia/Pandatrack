//
//  DateInterval+sevenDays.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + sevenDays

    /// The seven calendar days including today, ending one second before tomorrow begins.
    ///
    /// Starts six days before today in the current calendar and is not capped at the current time.
    static var sevenDays: DateInterval {
        DateInterval(start: Calendar.current.date(byAdding: .day, value: -7, to: .tomorrow)!, end: .endOfToday)
    }

}
