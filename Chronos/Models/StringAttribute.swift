//
//  StringAttribute.swift
//  Chronos
//

import Foundation


// MARK: StringAttribute

/// An immutable, identified text value whose display representations preserve the original text.
@objc(StringAttribute)
class StringAttribute: NSObject, BuiltinAttribute {

    /// Stable keyed-archive field names shared by encoding and decoding.
    enum Keys: String {
        /// The UUID retained across archived and copied representations.
        case id
        /// The original text, without localization or normalization.
        case string
    }

    // MARK: - Static properties

    static var supportsSecureCoding = true

    // MARK: - Life cycle methods

    /// Captures the mutable attribute's current text while preserving its identity.
    convenience init(from mutable: MutableStringAttribute) {
        self.init(mutable.string, id: mutable.id)
    }

    /// Creates an empty text attribute with a new identity.
    convenience override init() {
        self.init("")
    }

    /// Stores text verbatim, generating an identity unless one is supplied.
    required init(_ string: String, id: UUID = UUID()) {
        self.string = string
        self.id = id
    }

    required convenience init?(coder: NSCoder) {
        self.init(
                coder.decodeObject(forKey: Keys.string.rawValue) as! String,
                id: coder.decodeObject(forKey: Keys.id.rawValue) as! UUID
        )
    }

    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: Keys.id.rawValue)
        coder.encode(string, forKey: Keys.string.rawValue)
    }

    func copy(with zone: NSZone? = nil) -> Any {
        Self(string, id: id)
    }

    func mutableCopy(with zone: NSZone? = nil) -> Any {
        MutableStringAttribute(from: self)
    }

    // MARK: Properties

    let id: UUID

    /// The original text used unchanged for plain, localized, and accessibility descriptions.
    let string: String

    var value: Any {
        string
    }

    override var description: String {
        string.description
    }

    var localizedDescription: String {
        description
    }

    var accessibilityDescription: String {
        localizedDescription
    }

}
