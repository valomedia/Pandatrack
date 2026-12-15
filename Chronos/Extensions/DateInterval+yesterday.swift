//
//  DateInterval+yesterday.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + yesterday

    /// Yesterday's interval from `Date.startOfYesterday` through one second before today's start.
    ///
    /// Uses `Calendar.current` and its time zone rather than a fixed 24-hour duration.
    ///
    static var yesterday: DateInterval {
        DateInterval(start: Date.startOfYesterday, end: Date.endOfYesterday)
    }

}
