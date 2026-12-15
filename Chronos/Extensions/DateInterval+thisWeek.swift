//
//  DateInterval+thisWeek.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + thisWeek

    /// The current calendar week, from its start through one second before next week's start.
    ///
    /// Uses `Calendar.current` and its week rules, including the rest of the week rather than ending now.
    ///
    static var thisWeek: DateInterval {
        DateInterval(start: .startOfThisWeek, end: .endOfThisWeek)
    }

}
