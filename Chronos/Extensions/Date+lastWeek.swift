//
//  Date+lastWeek.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + lastWeek

    /// An alias for `startOfLastWeek`, the previous week's start under the current calendar's week rules.
    ///
    static var lastWeek: Date {
        .startOfLastWeek
    }

}
