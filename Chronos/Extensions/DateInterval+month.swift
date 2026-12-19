//
//  DateInterval+month.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + month

    /// The previous calendar month's interval, equivalent to `lastMonth` rather than `thisMonth`.
    static var month: DateInterval {
        .lastMonth
    }

}
