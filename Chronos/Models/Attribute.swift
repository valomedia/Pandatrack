//
//  Attribute.swift
//  Chronos
//

import Foundation


// MARK: Attribute

/// An attribute value with general, display, and accessibility text representations.
protocol Attribute {

    // MARK: - Properties

    /// A general-purpose textual representation of the value.
    var description: String { get }

    /// The value's text for display to the user.
    var localizedDescription: String { get }

    /// The value's text for assistive technologies such as VoiceOver.
    var accessibilityDescription: String { get }

}
