//
//  TimeInterval+minutes.swift
//  Chronos
//

import Foundation


// MARK: TimeInterval

extension TimeInterval {

    // MARK: + minutes

    /// The interval expressed in minutes, preserving any fractional part.
    var minutes: Double {
        self / 60.0
    }
}