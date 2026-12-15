//
//  DateInterval+year.swift
//  Chronos
//

import Foundation


// MARK: DateInterval

extension DateInterval {

    // MARK: + year

    /// An alias for `lastYear`, not the current year or a rolling twelve-month interval.
    ///
    static var year: DateInterval {
        .lastYear
    }

}
