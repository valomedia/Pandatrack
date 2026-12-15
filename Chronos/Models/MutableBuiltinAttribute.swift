//
//  MutableBuiltinAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutableBuiltinAttribute

/// An editable built-in value that can produce immutable snapshots and mutable copies.
protocol MutableBuiltinAttribute: Attribute, NSCopying, NSMutableCopying {

    // MARK: - Properties

    /// The identity carried into copies; changing it identifies the value as a different attribute.
    var id: UUID { get set }

    /// The type-erased payload; assignments must match the concrete attribute's value type.
    ///
    /// Built-in implementations force-cast assignments and trap for incompatible values.
    var value: Any { get set }

}
