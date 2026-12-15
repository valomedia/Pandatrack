//
//  Date+yesterday.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + yesterday

    /// An alias for `startOfYesterday`, one calendar day before today's start rather than 24 hours before now.
    ///
    static var yesterday: Date {
        .startOfYesterday
    }

}
