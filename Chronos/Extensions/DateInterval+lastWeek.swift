//
//  DateInterval+lastWeek.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + lastWeek

    /// The previous calendar week, ending one second before the current week begins.
    ///
    /// Boundaries follow the current calendar's week rules and time zone.
    static var lastWeek: DateInterval {
        DateInterval(start: .startOfLastWeek, end: .endOfLastWeek)
    }

}
