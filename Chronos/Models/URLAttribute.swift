//
//  URLAttribute.swift
//  Chronos
//

import Foundation


// MARK: URLAttribute

/// An immutable URL attribute with copyable identity and keyed-archive support.
@objc(URLAttribute)
class URLAttribute: NSObject, BuiltinAttribute {

    /// The keyed-archive fields for a URL attribute.
    enum Keys: String {
        /// The attribute's UUID field.
        case id
        /// The stored URL field.
        case url
    }

    // MARK: - Static properties

    /// Declares support for the `NSSecureCoding` protocol.
    static let supportsSecureCoding = true

    // MARK: - Life cycle methods

    /// Copies a mutable attribute's URL and identifier.
    convenience init(from mutable: MutableURLAttribute) {
        self.init(mutable.url, id: mutable.id)
    }

    /// Creates an attribute containing the relative URL `.` with a new identifier.
    convenience override init() {
        self.init(URL(string: ".")!)
    }

    /// Stores a URL with the supplied identifier, generating an ID by default.
    required init(_ url: URL, id: UUID = UUID()) {
        self.url = url
        self.id = id
    }

    /// Restores the URL and identifier from a keyed archive.
    ///
    /// Both fields must decode to their expected types; missing or mismatched values trap.
    required convenience init?(coder: NSCoder) {
        self.init(
                coder.decodeObject(forKey: Keys.url.rawValue) as! URL,
                id: coder.decodeObject(forKey: Keys.id.rawValue) as! UUID
        )
    }

    /// Archives the identifier and URL value.
    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: Keys.id.rawValue)
        coder.encode(url, forKey: Keys.url.rawValue)
    }

    /// Returns an immutable copy preserving the URL and identifier.
    func copy(with zone: NSZone? = nil) -> Any {
        Self(url, id: id)
    }

    /// Returns an editable copy preserving the URL and identifier.
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        MutableURLAttribute(from: self)
    }

    // MARK: - Properties

    /// The attribute's identifier, preserved when copying.
    let id: UUID

    /// The URL stored by this attribute, which may be relative.
    let url: URL

    /// The URL exposed as `Any` for generic attribute handling.
    var value: Any {
        url
    }

    /// Foundation's textual description of the stored URL.
    override var description: String {
        url.description
    }

    /// The URL description without additional locale-specific formatting.
    var localizedDescription: String {
        description
    }

    /// The URL display text reused for assistive technologies.
    var accessibilityDescription: String {
        localizedDescription
    }

}
