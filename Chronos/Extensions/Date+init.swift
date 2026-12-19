//
//  Date+init.swift
//  Chronos
//

import Foundation


// MARK: Date

extension Date {

    // MARK: + init

    /// Parses an ISO 8601 internet date-time string using the shared formatter.
    ///
    /// Returns `nil` when the formatter cannot parse the string.
    /// - Parameter iso8601DateString: The timestamp to parse with `.withInternetDateTime` options.
    init?(iso8601DateString: String) {
        guard let date = ISO8601DateFormatter.formatter.date(from: iso8601DateString) else { return nil }
        self = date
    }

}
