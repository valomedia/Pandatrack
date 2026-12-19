//
//  MutableURLAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutableURLAttribute

/// An editable URL attribute that can produce an immutable, archivable value.
@objc(MutableURLAttribute)
class MutableURLAttribute: NSObject, MutableBuiltinAttribute {

    // MARK: - Life cycle methods

    /// Copies an immutable attribute's URL and identifier for editing.
    convenience init(from immutable: URLAttribute) {
        self.init(immutable.url, id: immutable.id)
    }

    /// Creates an attribute containing the relative URL `.` with a new identifier.
    convenience override init() {
        self.init(from: URLAttribute())
    }

    /// Stores the initial URL and explicit identifier.
    required init(_ url: URL, id: UUID) {
        self.url = url
        self.id = id
    }

    /// Returns an immutable URL attribute preserving the value and identifier.
    func copy(with zone: NSZone? = nil) -> Any {
        URLAttribute(from: self)
    }

    /// Returns an independent editable copy with the same URL and identifier.
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        Self(url, id: id)
    }

    // MARK: - Properties

    /// The editable identifier carried into copies of this attribute.
    var id: UUID

    /// The editable URL, which may be relative.
    var url: URL

    /// The URL exposed through a type-erased editing interface.
    ///
    /// Assignments must cast to `URL`; incompatible types trap.
    var value: Any {
        get {
            url
        }
        set {
            url = newValue as! URL
        }
    }

    /// The current URL's Foundation description, obtained from an immutable snapshot.
    override var description: String {
        // TODO Replace this with a more efficient solution.
        URLAttribute(from: self).description
    }

    /// The URL display text obtained from an immutable snapshot without extra localization.
    var localizedDescription: String {
        // TODO Replace this with a more efficient solution.
        URLAttribute(from: self).localizedDescription
    }

    /// The URL accessibility text obtained from an immutable snapshot.
    var accessibilityDescription: String {
        // TODO Replace this with a more efficient solution.
        URLAttribute(from: self).accessibilityDescription
    }

}
