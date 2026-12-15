//
//  DateInterval+today.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + today

    /// Today's interval from `Date.startOfToday` through one second before `Date.startOfTomorrow`.
    ///
    /// Uses `Calendar.current` and includes the rest of today rather than ending now.
    ///
    static var today: DateInterval {
        DateInterval(start: Date.startOfToday, end: Date.endOfToday)
    }

}
