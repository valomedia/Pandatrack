//
//  DateInterval+today.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + today

    /// Today's interval from its start until one second before tomorrow begins.
    ///
    /// Uses the current calendar and time zone rather than a fixed 24-hour duration.
    static var today: DateInterval {
        DateInterval(start: Date.startOfToday, end: Date.endOfToday)
    }

}
