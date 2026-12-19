//
//  ISO8601DateFormatter+formatter.swift
//  Chronos
//

import Foundation


// MARK: ISO8601DateFormatter

extension ISO8601DateFormatter {

    // MARK: + formatter

    /// The shared ISO 8601 formatter configured for internet date-times without fractional seconds.
    ///
    /// Its time zone is set to the current time zone when the formatter is first created.
    static let formatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone.current
        return formatter
    }()

}
