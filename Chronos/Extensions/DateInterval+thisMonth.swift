//
//  DateInterval+thisMonth.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + thisMonth

    /// The current calendar month, ending one second before the next month begins.
    ///
    /// Uses the current calendar and is not capped at the current time.
    static var thisMonth: DateInterval {
        DateInterval(start: .startOfThisMonth, end: .endOfThisMonth)
    }

}
