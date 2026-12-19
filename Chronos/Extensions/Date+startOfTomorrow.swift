//
//  Date+startOfTomorrow.swift
//  Chronos
//

import Foundation

// MARK: Date

extension Date {

    // MARK: + startOfTomorrow

    /// Today's start advanced by one day in the current calendar, respecting time-zone transitions.
    static var startOfTomorrow: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: Date.startOfToday)!
    }

}
