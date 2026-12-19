//
//  NumberAttribute.swift
//  Chronos
//

import Foundation


// MARK: NumberAttribute

/// An immutable floating-point attribute with keyed archiving and localized display text.
@objc(NumberAttribute)
class NumberAttribute: NSObject, BuiltinAttribute {

    /// The keyed-archive fields for a numeric attribute.
    enum Keys: String {
        /// The attribute's UUID field.
        case id
        /// The stored floating-point value field.
        case number
    }

    // MARK: - Static properties

    /// Declares support for the `NSSecureCoding` protocol.
    static let supportsSecureCoding = true

    // MARK: - Life cycle methods

    /// Copies a mutable attribute's number and identifier.
    convenience init(from mutable: MutableNumberAttribute) {
        self.init(mutable.number, id: mutable.id)
    }

    /// Creates a zero-valued attribute with a new identifier.
    convenience override init() {
        self.init(0)
    }

    /// Stores a number with the supplied identifier, generating an ID by default.
    required init(_ number: Double, id: UUID = UUID()) {
        self.number = number
        self.id = id
    }

    /// Restores the number and identifier from a keyed archive.
    ///
    /// Both fields must decode to their expected types; missing or mismatched values trap.
    required convenience init?(coder: NSCoder) {
        self.init(
                coder.decodeObject(forKey: Keys.number.rawValue) as! Double,
                id: coder.decodeObject(forKey: Keys.id.rawValue) as! UUID
        )
    }

    /// Archives the identifier and floating-point value.
    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: Keys.id.rawValue)
        coder.encode(number, forKey: Keys.number.rawValue)
    }

    /// Returns an immutable copy preserving the number and identifier.
    func copy(with zone: NSZone? = nil) -> Any {
        Self(number, id: id)
    }

    /// Returns an editable copy preserving the number and identifier.
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        MutableNumberAttribute(from: self)
    }

    // MARK: - Properties

    /// The attribute's identifier, preserved when copying.
    let id: UUID

    /// The floating-point value stored by this attribute.
    let number: Double

    /// The number exposed as `Any` for generic attribute handling.
    var value: Any {
        number
    }

    /// The number's standard textual representation.
    override var description: String {
        number.description
    }

    /// Locale-formatted number text on iOS or Mac Catalyst 15 and later.
    ///
    /// Earlier systems use the number's standard description.
    var localizedDescription: String {
        if #available(macCatalyst 15.0, iOS 15.0, *) {
            return number.formatted(.number)
        } else {
            // Fallback on earlier versions
            return description
        }
    }

    /// The localized display text reused for assistive technologies.
    var accessibilityDescription: String {
        localizedDescription
    }

}
