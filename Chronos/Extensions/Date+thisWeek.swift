//
//  Date+thisWeek.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + thisWeek

    /// An alias for `startOfThisWeek`, the current week's start under the current calendar's week rules.
    ///
    static var thisWeek: Date {
        .startOfThisWeek
    }

}
