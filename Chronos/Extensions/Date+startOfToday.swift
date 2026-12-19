//
//  Date+startOfToday.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfToday

    /// The start of today in the current calendar and time zone.
    static var startOfToday: Date {
        Calendar.current.startOfDay(for: Date())
    }

}
