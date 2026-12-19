//
//  DateInterval+lastYear.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + lastYear

    /// The previous calendar year, ending one second before the current year begins.
    ///
    /// Boundaries use the current calendar and time zone.
    static var lastYear: DateInterval {
        DateInterval(start: .startOfLastYear, end: .endOfLastYear)
    }

}
