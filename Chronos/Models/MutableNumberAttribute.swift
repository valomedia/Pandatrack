//
//  MutableNumberAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutableNumberAttribute

/// An editable floating-point attribute that can produce an immutable, archivable value.
@objc(MutableNumberAttribute)
class MutableNumberAttribute: NSObject, MutableBuiltinAttribute {

    // MARK: Life cycle methods

    /// Copies an immutable attribute's number and identifier for editing.
    convenience init(from immutable: NumberAttribute) {
        self.init(immutable.number, id: immutable.id)
    }

    /// Creates a zero-valued attribute with a new identifier.
    convenience override init() {
        self.init(from: NumberAttribute())
    }

    /// Stores the initial floating-point value and explicit identifier.
    required init(_ number: Double, id: UUID) {
        self.number = number
        self.id = id
    }

    /// Returns an immutable numeric attribute preserving the value and identifier.
    func copy(with zone: NSZone? = nil) -> Any {
        NumberAttribute(from: self)
    }

    /// Returns an independent editable copy with the same number and identifier.
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        Self(number, id: id)
    }

    // MARK: Properties

    /// The editable identifier carried into copies of this attribute.
    var id: UUID

    /// The editable floating-point value.
    var number: Double

    /// The number exposed through a type-erased editing interface.
    ///
    /// Assignments must cast to `Double`; incompatible types trap.
    var value: Any {
        get {
            number
        }
        set {
            number = newValue as! Double
        }
    }

    /// The current number's standard textual representation.
    override var description: String {
        NumberAttribute(from: self).description
    }

    /// The display text produced by an immutable numeric snapshot, including its locale formatting.
    var localizedDescription: String {
        NumberAttribute(from: self).localizedDescription
    }

    /// The accessibility text produced by an immutable numeric snapshot.
    var accessibilityDescription: String {
        NumberAttribute(from: self).accessibilityDescription
    }

}
