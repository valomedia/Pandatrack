//
//  URLAttribute.swift
//  Chronos
//

import Foundation


// MARK: URLAttribute

/// An immutable, identified URL value whose text representations use Foundation's description.
@objc(URLAttribute)
class URLAttribute: NSObject, BuiltinAttribute {

    /// Stable keyed-archive field names shared by encoding and decoding.
    enum Keys: String {
        /// The UUID retained across archived and copied representations.
        case id
        /// The stored URL, including any relative form or base URL.
        case url
    }

    // MARK: - Static properties

    static let supportsSecureCoding = true

    // MARK: - Life cycle methods

    /// Captures the mutable attribute's current URL while preserving its identity.
    convenience init(from mutable: MutableURLAttribute) {
        self.init(mutable.url, id: mutable.id)
    }

    /// Creates an attribute containing the relative URL `.` with a new identity.
    convenience override init() {
        self.init(URL(string: ".")!)
    }

    /// Stores a URL unchanged, generating an identity unless one is supplied.
    ///
    /// Relative URLs are accepted, and no network or resource availability check is performed.
    required init(_ url: URL, id: UUID = UUID()) {
        self.url = url
        self.id = id
    }

    required convenience init?(coder: NSCoder) {
        self.init(
                coder.decodeObject(forKey: Keys.url.rawValue) as! URL,
                id: coder.decodeObject(forKey: Keys.id.rawValue) as! UUID
        )
    }

    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: Keys.id.rawValue)
        coder.encode(url, forKey: Keys.url.rawValue)
    }

    func copy(with zone: NSZone? = nil) -> Any {
        Self(url, id: id)
    }

    func mutableCopy(with zone: NSZone? = nil) -> Any {
        MutableURLAttribute(from: self)
    }

    // MARK: - Properties

    let id: UUID

    /// The stored URL; callers decide whether to resolve or open it.
    let url: URL

    var value: Any {
        url
    }

    override var description: String {
        url.description
    }

    var localizedDescription: String {
        description
    }

    var accessibilityDescription: String {
        localizedDescription
    }

}
