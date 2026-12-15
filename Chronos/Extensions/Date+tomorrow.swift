//
//  Date+tomorrow.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + tomorrow

    /// An alias for `startOfTomorrow`, one calendar day after today's start rather than 24 hours from now.
    ///
    static var tomorrow: Date {
        .startOfTomorrow
    }

}
