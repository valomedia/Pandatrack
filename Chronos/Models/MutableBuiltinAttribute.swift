//
//  MutableBuiltinAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutableBuiltinAttribute

/// An editable built-in value that can produce immutable and mutable copies.
protocol MutableBuiltinAttribute: Attribute, NSCopying, NSMutableCopying {

    // MARK: - Properties

    /// The editable identifier carried into copies of the attribute.
    var id: UUID { get set }

    /// The underlying value, type-erased for editing through a common interface.
    ///
    /// Assignments must match the concrete attribute's value type.
    var value: Any { get set }

}
