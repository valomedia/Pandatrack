//
//  RelativeDateTimeFormatter+formatter.swift
//  Chronos
//

import Foundation


// MARK: RelativeDateTimeFormatter

extension RelativeDateTimeFormatter {

    // MARK: + formatter

    /// Shared relative-date formatter that prefers named periods such as yesterday when available.
    ///
    /// Uses the formatter's default locale; reconfiguration affects every caller.
    ///
    static let formatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.dateTimeStyle = .named
        return formatter
    }()

}
