//
//  DateInterval+thisYear.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + thisYear

    /// The current calendar year, ending one second before the next year begins.
    ///
    /// Uses the current calendar and is not capped at the current time.
    static var thisYear: DateInterval {
        DateInterval(start: .startOfThisYear, end: .endOfThisYear)
    }

}
