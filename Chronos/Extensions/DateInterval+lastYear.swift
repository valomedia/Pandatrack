//
//  DateInterval+lastYear.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + lastYear

    /// The previous calendar year, from its start through one second before this year's start.
    ///
    /// Uses `Calendar.current` and its time zone, not a fixed number of days.
    ///
    static var lastYear: DateInterval {
        DateInterval(start: .startOfLastYear, end: .endOfLastYear)
    }

}
