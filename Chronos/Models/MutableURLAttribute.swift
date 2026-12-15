//
//  MutableURLAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutableURLAttribute

/// An editable URL attribute that can produce immutable snapshots with the same identity.
@objc(MutableURLAttribute)
class MutableURLAttribute: NSObject, MutableBuiltinAttribute {

    // MARK: - Life cycle methods

    /// Starts an editable copy with the immutable attribute's URL and identity.
    convenience init(from immutable: URLAttribute) {
        self.init(immutable.url, id: immutable.id)
    }

    convenience override init() {
        self.init(from: URLAttribute())
    }

    /// Stores a URL and caller-supplied identity without checking the referenced resource.
    required init(_ url: URL, id: UUID) {
        self.url = url
        self.id = id
    }

    func copy(with zone: NSZone? = nil) -> Any {
        URLAttribute(from: self)
    }

    func mutableCopy(with zone: NSZone? = nil) -> Any {
        Self(url, id: id)
    }

    // MARK: - Properties

    var id: UUID

    /// The editable URL, which may be relative and is not resolved or opened automatically.
    var url: URL

    /// The URL as `Any`; assignments must cast to `URL` or they trap.
    var value: Any {
        get {
            url
        }
        set {
            url = newValue as! URL
        }
    }

    override var description: String {
        // TODO Replace this with a more efficient solution.
        URLAttribute(from: self).description
    }

    var localizedDescription: String {
        // TODO Replace this with a more efficient solution.
        URLAttribute(from: self).localizedDescription
    }

    var accessibilityDescription: String {
        // TODO Replace this with a more efficient solution.
        URLAttribute(from: self).accessibilityDescription
    }

}
