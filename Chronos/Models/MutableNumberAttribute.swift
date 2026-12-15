//
//  MutableNumberAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutableNumberAttribute

/// An editable floating-point attribute that can produce immutable snapshots with the same identity.
@objc(MutableNumberAttribute)
class MutableNumberAttribute: NSObject, MutableBuiltinAttribute {

    // MARK: Life cycle methods

    /// Starts an editable copy with the immutable attribute's number and identity.
    convenience init(from immutable: NumberAttribute) {
        self.init(immutable.number, id: immutable.id)
    }

    convenience override init() {
        self.init(from: NumberAttribute())
    }

    /// Stores an unrounded number and caller-supplied identity without validating the number.
    required init(_ number: Double, id: UUID) {
        self.number = number
        self.id = id
    }

    func copy(with zone: NSZone? = nil) -> Any {
        NumberAttribute(from: self)
    }

    func mutableCopy(with zone: NSZone? = nil) -> Any {
        Self(number, id: id)
    }

    // MARK: Properties

    var id: UUID

    /// The editable floating-point payload, without range restrictions or rounding.
    var number: Double

    /// The numeric payload as `Any`; assignments must cast to `Double` or they trap.
    var value: Any {
        get {
            number
        }
        set {
            number = newValue as! Double
        }
    }

    override var description: String {
        NumberAttribute(from: self).description
    }

    var localizedDescription: String {
        NumberAttribute(from: self).localizedDescription
    }

    var accessibilityDescription: String {
        NumberAttribute(from: self).accessibilityDescription
    }

}
