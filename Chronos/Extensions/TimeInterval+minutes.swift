//
//  TimeInterval+minutes.swift
//  Chronos
//

import Foundation


// MARK: TimeInterval

extension TimeInterval {

    // MARK: + minutes

    /// This duration in minutes, preserving its sign and fractional part.
    ///
    var minutes: Double {
        self / 60.0
    }
}