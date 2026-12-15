//
//  Date+day.swift
//  Chronos
//

import Foundation


// MARK: Date

extension Date {

    // MARK: + day

    /// The start of the day containing this date in `Calendar.current` and its time zone.
    ///
    var day: Date {
        Calendar.current.startOfDay(for: self)
    }

}