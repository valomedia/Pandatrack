//
//  MutableStringAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutableStringAttribute

/// An editable text attribute that can produce an immutable, archivable value.
@objc(MutableStringAttribute)
class MutableStringAttribute: NSObject, MutableBuiltinAttribute {

    // MARK: - Life cycle methods

    /// Copies an immutable attribute's text and identifier for editing.
    convenience init(from immutable: StringAttribute) {
        self.init(immutable.string, id: immutable.id)
    }

    /// Creates an empty text attribute with a new identifier.
    convenience override init() {
        self.init(from: StringAttribute())
    }

    /// Stores the initial text and explicit identifier.
    required init(_ string: String, id: UUID) {
        self.string = string
        self.id = id
    }

    /// Returns an immutable text attribute preserving the value and identifier.
    func copy(with zone: NSZone? = nil) -> Any {
        StringAttribute(from: self)
    }

    /// Returns an independent editable copy with the same text and identifier.
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        Self(string, id: id)
    }

    // MARK: - Properties

    /// The editable identifier carried into copies of this attribute.
    var id: UUID

    /// The editable text stored by this attribute.
    var string: String

    /// The text exposed through a type-erased editing interface.
    ///
    /// Assignments must cast to `String`; incompatible types trap.
    var value: Any {
        get {
            string
        }
        set {
            string = newValue as! String
        }
    }

    /// The current text without additional formatting.
    override var description: String {
        StringAttribute(from: self).description
    }

    /// The current text unchanged, without localization lookup.
    var localizedDescription: String {
        StringAttribute(from: self).localizedDescription
    }

    /// The current text reused for assistive technologies.
    var accessibilityDescription: String {
        StringAttribute(from: self).accessibilityDescription
    }

}
