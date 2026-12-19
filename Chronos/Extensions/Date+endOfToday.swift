//
//  Date+endOfToday.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + endOfToday

    /// One second before tomorrow begins in the current calendar and time zone.
    static var endOfToday: Date {
        .startOfTomorrow - 1
    }

}
