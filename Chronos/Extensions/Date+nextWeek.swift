//
//  Date+nextWeek.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + nextWeek

    /// An alias for `startOfNextWeek`, the next week's start under the current calendar's week rules.
    ///
    static var nextWeek: Date {
        .startOfNextWeek
    }

}
