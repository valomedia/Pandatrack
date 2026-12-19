//
//  DateInterval+week.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + week

    /// The previous calendar week's interval, equivalent to `lastWeek` rather than `thisWeek`.
    static var week: DateInterval {
        .lastWeek
    }

}
