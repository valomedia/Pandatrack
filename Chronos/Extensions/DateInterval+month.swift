//
//  DateInterval+month.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + month

    /// An alias for `lastMonth`, not the current month or a rolling thirty-day interval.
    ///
    static var month: DateInterval {
        .lastMonth
    }

}
