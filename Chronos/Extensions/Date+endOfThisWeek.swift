//
//  Date+endOfThisWeek.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfThisWeek

    /// One second before the next week begins, using the current calendar's week rules.
    static var endOfThisWeek: Date {
        .startOfNextWeek - 1
    }

}
