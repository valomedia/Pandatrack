//
//  Date+day.swift
//  Chronos
//

import Foundation


// MARK: Date

extension Date {

    // MARK: + day

    /// The start of this date's day in the current calendar and time zone.
    var day: Date {
        Calendar.current.startOfDay(for: self)
    }

}