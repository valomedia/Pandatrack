//
//  ISO8601DateFormatter+formatter.swift
//  Chronos
//

import Foundation


// MARK: ISO8601DateFormatter

extension ISO8601DateFormatter {

    // MARK: + formatter

    /// Shared ISO 8601 internet-date-time formatter without fractional seconds.
    ///
    /// Captures the current time zone when first initialized.
    /// Reconfiguring this instance also affects `Date(iso8601DateString:)`.
    ///
    static let formatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone.current
        return formatter
    }()

}
