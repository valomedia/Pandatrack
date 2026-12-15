//
//  DateInterval+twelveMonths.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + twelveMonths

    /// The twelve-calendar-month interval including this month, ending one second before next month's start.
    ///
    /// Starts twelve calendar months before `Date.startOfNextMonth`.
    /// Uses `Calendar.current` and includes the rest of this month rather than ending now.
    /// Traps if the calendar cannot compute the starting date.
    ///
    static var twelveMonths: DateInterval {
        DateInterval(
                start: Calendar.current.date(byAdding: .month, value: -12, to: .startOfNextMonth)!,
                end: .endOfThisMonth)
    }

}
