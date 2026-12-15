//
//  Date+lastYear.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + lastYear

    /// An alias for `startOfLastYear`, the previous year's start in `Calendar.current`.
    ///
    static var lastYear: Date {
        .startOfLastYear
    }

}
