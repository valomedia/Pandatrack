//
//  BuiltinAttribute.swift
//  Chronos
//

import Foundation


// MARK: BuiltinAttribute

/// An immutable built-in value with identity, copy support, and keyed archiving.
protocol BuiltinAttribute: Attribute, NSCopying, NSMutableCopying, NSSecureCoding {

    // MARK: - Properties

    /// The value's identity, preserved when making immutable or mutable copies.
    var id: UUID { get }

    /// The underlying typed payload exposed through a common type-erased interface.
    var value: Any { get }

}
