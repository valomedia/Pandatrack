//
//  Date+endOfYesterday.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfYesterday

    /// One second before today begins in the current calendar and time zone.
    static var endOfYesterday: Date {
        .startOfToday - 1
    }

}
