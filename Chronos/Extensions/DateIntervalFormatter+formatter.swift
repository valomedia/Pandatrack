//
//  DateIntervalFormatter+formatter.swift
//  Chronos
//

import Foundation


// MARK: DateIntervalFormatter

extension DateIntervalFormatter {

    // MARK: + formatter

    /// Shared formatter for localized short date ranges with no time component.
    ///
    /// Reconfiguring this instance changes formatting for every caller.
    ///
    static let formatter: DateIntervalFormatter = {
        let formatter = DateIntervalFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }()
}
