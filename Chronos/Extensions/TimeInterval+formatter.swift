//
//  TimeInterval+formatter.swift
//  Chronos
//

import Foundation


// MARK: TimeInterval

extension TimeInterval {

    // MARK: + formatter

    /// Shared duration formatter using full unit names and only hours and minutes.
    ///
    /// Reconfiguring this instance changes formatting for every caller.
    ///
    static let formatter: DateComponentsFormatter = {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = .full
        return formatter
    }()

}
