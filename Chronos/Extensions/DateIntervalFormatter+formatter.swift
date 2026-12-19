//
//  DateIntervalFormatter+formatter.swift
//  Chronos
//

import Foundation


// MARK: DateIntervalFormatter

extension DateIntervalFormatter {

    // MARK: + formatter

    /// The shared interval formatter configured with short dates and no time components.
    static let formatter: DateIntervalFormatter = {
        let formatter = DateIntervalFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }()
}
