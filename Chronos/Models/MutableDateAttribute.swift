//
//  MutableDateAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutableDateAttribute

/// An editable date attribute with an identifier and a time-display preference.
@objc(MutableDateAttribute)
class MutableDateAttribute: NSObject, MutableBuiltinAttribute {

    // MARK: - Life cycle methods

    /// Copies an immutable attribute's date, time-display preference, and identifier.
    convenience init(from immutable: DateAttribute) {
        self.init(immutable.date, showTime: immutable.showTime, id: immutable.id)
    }

    /// Creates an attribute for the current date with a new ID and time display disabled.
    convenience override init() {
        self.init(from: DateAttribute())
    }

    /// Stores the initial date, time-display preference, and explicit identifier.
    required init(_ date: Date, showTime: Bool, id: UUID) {
        self.date = date
        self.showTime = showTime
        self.id = id
    }

    /// Returns an immutable copy of the date and identifier with time display disabled.
    ///
    /// Conversion through `DateAttribute(from:)` does not forward `showTime`.
    func copy(with zone: NSZone? = nil) -> Any {
        DateAttribute(from: self)
    }

    /// Returns an editable copy preserving the date, time-display preference, and identifier.
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        Self(date, showTime: showTime, id: id)
    }

    // MARK: - Properties

    /// The editable identifier carried into copies of this attribute.
    var id: UUID

    /// The editable instant stored by this attribute.
    var date: Date

    /// The time-display preference retained by mutable copies.
    ///
    /// Immutable conversion and the description accessors do not forward this flag.
    var showTime: Bool

    /// The date exposed through a type-erased editing interface.
    ///
    /// Assignments must contain a `Date`; other types trap.
    /// Updating the value leaves `showTime` unchanged.
    var value: Any {
        get {
            date
        }
        set {
            date = newValue as! Date
        }
    }

    /// Foundation's general-purpose description of the current date.
    override var description: String {
        DateAttribute(from: self).description
    }

    /// A short localized date without time, using an immutable snapshot with `showTime` off.
    var localizedDescription: String {
        DateAttribute(from: self).localizedDescription
    }

    /// A long localized date without time, using an immutable snapshot with `showTime` off.
    var accessibilityDescription: String {
        DateAttribute(from: self).accessibilityDescription
    }

}
