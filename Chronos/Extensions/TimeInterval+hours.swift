//
//  TimeInterval+hours.swift
//  Chronos
//

import Foundation


// MARK: TimeInterval

extension TimeInterval {

    // MARK: + hours

    /// The interval expressed in hours, preserving any fractional part.
    var hours: Double {
        minutes / 60.0
    }
}