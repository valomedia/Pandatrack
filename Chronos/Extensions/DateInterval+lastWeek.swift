//
//  DateInterval+lastWeek.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + lastWeek

    /// The previous calendar week, from its start through one second before this week's start.
    ///
    /// Uses `Calendar.current`, including its time zone and week rules.
    ///
    static var lastWeek: DateInterval {
        DateInterval(start: .startOfLastWeek, end: .endOfLastWeek)
    }

}
