//
//  MutablePercentageAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutablePercentageAttribute

/// An editable integer percentage that can produce immutable snapshots with the same identity.
@objc(MutablePercentageAttribute)
class MutablePercentageAttribute: NSObject, MutableBuiltinAttribute {

    // MARK: - Life cycle methods

    /// Starts an editable copy with the immutable attribute's percentage and identity.
    convenience init(from immutable: PercentageAttribute) {
        self.init(immutable.percentage, id: immutable.id)
    }

    convenience override init() {
        self.init(from: PercentageAttribute())
    }

    /// Stores a percentage and caller-supplied identity without clamping to 0...100.
    required init(_ percentage: Int, id: UUID) {
        self.percentage = percentage
        self.id = id
    }

    func copy(with zone: NSZone? = nil) -> Any {
        PercentageAttribute(from: self)
    }

    func mutableCopy(with zone: NSZone? = nil) -> Any {
        Self(percentage, id: id)
    }

    // MARK: - Properties

    var id: UUID

    /// The editable integer percentage; callers are responsible for any range restrictions.
    var percentage: Int

    /// The percentage as `Any`; assignments must cast to `Int` or they trap.
    var value: Any {
        get {
            percentage
        }
        set {
            percentage = newValue as! Int
        }
    }

    override var description: String {
        PercentageAttribute(from: self).description
    }

    var localizedDescription: String {
        PercentageAttribute(from: self).localizedDescription
    }

    var accessibilityDescription: String {
        PercentageAttribute(from: self).accessibilityDescription
    }

}
