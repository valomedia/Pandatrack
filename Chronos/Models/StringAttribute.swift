//
//  StringAttribute.swift
//  Chronos
//

import Foundation


// MARK: StringAttribute

/// An immutable text attribute with copyable identity and keyed-archive support.
@objc(StringAttribute)
class StringAttribute: NSObject, BuiltinAttribute {

    /// The keyed-archive fields for a text attribute.
    enum Keys: String {
        /// The attribute's UUID field.
        case id
        /// The stored text field.
        case string
    }

    // MARK: - Static properties

    /// Declares support for the `NSSecureCoding` protocol.
    static var supportsSecureCoding = true

    // MARK: - Life cycle methods

    /// Copies a mutable attribute's text and identifier.
    convenience init(from mutable: MutableStringAttribute) {
        self.init(mutable.string, id: mutable.id)
    }

    /// Creates an empty text attribute with a new identifier.
    convenience override init() {
        self.init("")
    }

    /// Stores text with the supplied identifier, generating an ID by default.
    required init(_ string: String, id: UUID = UUID()) {
        self.string = string
        self.id = id
    }

    /// Restores the text and identifier from a keyed archive.
    ///
    /// Both fields must decode to their expected types; missing or mismatched values trap.
    required convenience init?(coder: NSCoder) {
        self.init(
                coder.decodeObject(forKey: Keys.string.rawValue) as! String,
                id: coder.decodeObject(forKey: Keys.id.rawValue) as! UUID
        )
    }

    /// Archives the identifier and text value.
    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: Keys.id.rawValue)
        coder.encode(string, forKey: Keys.string.rawValue)
    }

    /// Returns an immutable copy preserving the text and identifier.
    func copy(with zone: NSZone? = nil) -> Any {
        Self(string, id: id)
    }

    /// Returns an editable copy preserving the text and identifier.
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        MutableStringAttribute(from: self)
    }

    // MARK: Properties

    /// The attribute's identifier, preserved when copying.
    let id: UUID

    /// The text stored by this attribute.
    let string: String

    /// The text exposed as `Any` for generic attribute handling.
    var value: Any {
        string
    }

    /// The stored text without additional formatting.
    override var description: String {
        string.description
    }

    /// The stored text unchanged, without localization lookup.
    var localizedDescription: String {
        description
    }

    /// The stored text reused for assistive technologies.
    var accessibilityDescription: String {
        localizedDescription
    }

}
