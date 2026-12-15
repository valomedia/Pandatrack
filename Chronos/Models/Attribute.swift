//
//  Attribute.swift
//  Chronos
//

import Foundation


// MARK: Attribute

/// Supplies plain, localized, and accessible text representations of an attribute value.
protocol Attribute {

    // MARK: - Properties

    /// A plain text representation of the stored value, without display-specific formatting.
    var description: String { get }

    /// Text suitable for display, using locale-aware formatting where the value supports it.
    var localizedDescription: String { get }

    /// Text suitable for assistive technologies, expanding the display format when useful.
    var accessibilityDescription: String { get }

}
