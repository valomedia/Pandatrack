//
//  Date+nextYear.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + nextYear

    /// An alias for `startOfNextYear`, the next year's start in `Calendar.current`.
    ///
    static var nextYear: Date {
        .startOfNextYear
    }

}
