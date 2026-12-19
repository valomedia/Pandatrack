//
//  MutablePercentageAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutablePercentageAttribute

/// An editable integer percentage attribute that can produce an immutable, archivable value.
@objc(MutablePercentageAttribute)
class MutablePercentageAttribute: NSObject, MutableBuiltinAttribute {

    // MARK: - Life cycle methods

    /// Copies an immutable attribute's percentage and identifier for editing.
    convenience init(from immutable: PercentageAttribute) {
        self.init(immutable.percentage, id: immutable.id)
    }

    /// Creates a zero-percent attribute with a new identifier.
    convenience override init() {
        self.init(from: PercentageAttribute())
    }

    /// Stores the initial integer percentage and explicit identifier without range validation.
    required init(_ percentage: Int, id: UUID) {
        self.percentage = percentage
        self.id = id
    }

    /// Returns an immutable percentage attribute preserving the value and identifier.
    func copy(with zone: NSZone? = nil) -> Any {
        PercentageAttribute(from: self)
    }

    /// Returns an independent editable copy with the same percentage and identifier.
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        Self(percentage, id: id)
    }

    // MARK: - Properties

    /// The editable identifier carried into copies of this attribute.
    var id: UUID

    /// The editable integer percentage, without automatic range clamping.
    var percentage: Int

    /// The integer percentage exposed through a type-erased editing interface.
    ///
    /// Assignments must cast to `Int`; incompatible types trap.
    var value: Any {
        get {
            percentage
        }
        set {
            percentage = newValue as! Int
        }
    }

    /// The current integer followed by a percent sign.
    override var description: String {
        PercentageAttribute(from: self).description
    }

    /// The percent display text produced by an immutable snapshot of the current value.
    var localizedDescription: String {
        PercentageAttribute(from: self).localizedDescription
    }

    /// The accessibility text produced by an immutable percentage snapshot.
    var accessibilityDescription: String {
        PercentageAttribute(from: self).accessibilityDescription
    }

}
