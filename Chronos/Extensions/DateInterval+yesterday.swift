//
//  DateInterval+yesterday.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + yesterday

    /// Yesterday's interval from its start until one second before today begins.
    ///
    /// Uses the current calendar and time zone rather than a fixed 24-hour duration.
    static var yesterday: DateInterval {
        DateInterval(start: Date.startOfYesterday, end: Date.endOfYesterday)
    }

}
