//
//  Date+thisYear.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + thisYear

    /// An alias for `startOfThisYear`, the current year's start in `Calendar.current`.
    ///
    static var thisYear: Date {
        .startOfThisYear
    }

}
