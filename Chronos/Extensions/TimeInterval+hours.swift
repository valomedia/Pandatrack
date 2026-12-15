//
//  TimeInterval+hours.swift
//  Chronos
//

import Foundation


// MARK: TimeInterval

extension TimeInterval {

    // MARK: + hours

    /// This duration in hours, preserving its sign and fractional part.
    ///
    var hours: Double {
        minutes / 60.0
    }
}