//
//  DateInterval+twelveMonths.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + twelveMonths

    /// Twelve calendar months including this month, ending one second before the next month begins.
    ///
    /// Starts twelve months before the next month's start in the current calendar.
    /// The interval is not capped at the current time.
    static var twelveMonths: DateInterval {
        DateInterval(
                start: Calendar.current.date(byAdding: .month, value: -12, to: .startOfNextMonth)!,
                end: .endOfThisMonth)
    }

}
