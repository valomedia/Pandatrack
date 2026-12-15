//
//  MutableStringAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutableStringAttribute

/// An editable text attribute that can produce immutable snapshots with the same identity.
@objc(MutableStringAttribute)
class MutableStringAttribute: NSObject, MutableBuiltinAttribute {

    // MARK: - Life cycle methods

    /// Starts an editable copy with the immutable attribute's original text and identity.
    convenience init(from immutable: StringAttribute) {
        self.init(immutable.string, id: immutable.id)
    }

    convenience override init() {
        self.init(from: StringAttribute())
    }

    /// Stores text verbatim with the caller-supplied identity.
    required init(_ string: String, id: UUID) {
        self.string = string
        self.id = id
    }

    func copy(with zone: NSZone? = nil) -> Any {
        StringAttribute(from: self)
    }

    func mutableCopy(with zone: NSZone? = nil) -> Any {
        Self(string, id: id)
    }

    // MARK: - Properties

    var id: UUID

    /// The editable text, displayed without localization or normalization.
    var string: String

    /// The text as `Any`; assignments must cast to `String` or they trap.
    var value: Any {
        get {
            string
        }
        set {
            string = newValue as! String
        }
    }

    override var description: String {
        StringAttribute(from: self).description
    }

    var localizedDescription: String {
        StringAttribute(from: self).localizedDescription
    }

    var accessibilityDescription: String {
        StringAttribute(from: self).accessibilityDescription
    }

}
