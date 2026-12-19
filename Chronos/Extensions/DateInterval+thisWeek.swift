//
//  DateInterval+thisWeek.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + thisWeek

    /// The current calendar week, ending one second before the next week begins.
    ///
    /// Follows the current calendar's week rules and is not capped at the current time.
    static var thisWeek: DateInterval {
        DateInterval(start: .startOfThisWeek, end: .endOfThisWeek)
    }

}
