//
//  DateInterval+week.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + week

    /// An alias for `lastWeek`, not the current week or a rolling seven-day interval.
    ///
    static var week: DateInterval {
        .lastWeek
    }

}
