//
//  Date+endOfLastWeek.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfLastWeek

    /// One second before the current week begins, using the current calendar's week rules.
    static var endOfLastWeek: Date {
        .startOfThisWeek - 1
    }

}
