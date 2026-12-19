//
//  RelativeDateTimeFormatter+formatter.swift
//  Chronos
//

import Foundation


// MARK: RelativeDateTimeFormatter

extension RelativeDateTimeFormatter {

    // MARK: + formatter

    /// The shared relative-date formatter that prefers named expressions such as "yesterday".
    static let formatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.dateTimeStyle = .named
        return formatter
    }()

}
