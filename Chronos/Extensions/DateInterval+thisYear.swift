//
//  DateInterval+thisYear.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + thisYear

    /// The current calendar year, from its start through one second before next year's start.
    ///
    /// Uses `Calendar.current` and includes the rest of the year, not just time already elapsed.
    ///
    static var thisYear: DateInterval {
        DateInterval(start: .startOfThisYear, end: .endOfThisYear)
    }

}
