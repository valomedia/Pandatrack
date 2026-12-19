//
//  BuiltinAttribute.swift
//  Chronos
//

import Foundation


// MARK: BuiltinAttribute

/// A read-only built-in value that supports keyed archiving and immutable or mutable copies.
protocol BuiltinAttribute: Attribute, NSCopying, NSMutableCopying, NSSecureCoding {

    // MARK: - Properties

    /// The value's identifier, preserved when creating copies.
    var id: UUID { get }

    /// The underlying value, type-erased for generic attribute handling.
    var value: Any { get }

}
