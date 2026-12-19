//
//  Date+startOfYesterday.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfYesterday

    /// Today's start moved back one day in the current calendar, respecting time-zone transitions.
    static var startOfYesterday: Date {
        Calendar.current.date(byAdding: .day, value: -1, to: Date.startOfToday)!
    }

}
