//
//  DateInterval+thisMonth.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + thisMonth

    /// The current calendar month, from its start through one second before next month's start.
    ///
    /// Uses `Calendar.current` and includes the rest of the month, not just time already elapsed.
    ///
    static var thisMonth: DateInterval {
        DateInterval(start: .startOfThisMonth, end: .endOfThisMonth)
    }

}
