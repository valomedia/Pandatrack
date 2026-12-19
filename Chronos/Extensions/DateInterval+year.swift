//
//  DateInterval+year.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + year

    /// The previous calendar year's interval, equivalent to `lastYear` rather than `thisYear`.
    static var year: DateInterval {
        .lastYear
    }

}
