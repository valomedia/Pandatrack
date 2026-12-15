//
//  Date+init.swift
//  Chronos
//

import Foundation


// MARK: Date

extension Date {

    // MARK: + init

    /// Parses a date using the shared ISO 8601 formatter, returning `nil` if parsing fails.
    ///
    /// The formatter uses `.withInternetDateTime`, without the fractional-seconds option.
    ///
    init?(iso8601DateString: String) {
        guard let date = ISO8601DateFormatter.formatter.date(from: iso8601DateString) else { return nil }
        self = date
    }

}
