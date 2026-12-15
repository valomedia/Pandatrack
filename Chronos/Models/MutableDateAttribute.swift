//
//  MutableDateAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutableDateAttribute

/// An editable date attribute that preserves identity when copied.
///
/// Immutable snapshots and localized descriptions use date-only formatting,
/// because conversion through `DateAttribute.init(from:)` does not carry over `showTime`.
@objc(MutableDateAttribute)
class MutableDateAttribute: NSObject, MutableBuiltinAttribute {

    // MARK: - Life cycle methods

    /// Starts an editable copy preserving the instant, time-display flag, and identity.
    convenience init(from immutable: DateAttribute) {
        self.init(immutable.date, showTime: immutable.showTime, id: immutable.id)
    }

    convenience override init() {
        self.init(from: DateAttribute())
    }

    /// Stores an instant, time-display preference, and caller-supplied identity.
    required init(_ date: Date, showTime: Bool, id: UUID) {
        self.date = date
        self.showTime = showTime
        self.id = id
    }

    /// Produces an immutable snapshot with the same instant and identity but `showTime` set to false.
    func copy(with zone: NSZone? = nil) -> Any {
        DateAttribute(from: self)
    }

    func mutableCopy(with zone: NSZone? = nil) -> Any {
        Self(date, showTime: showTime, id: id)
    }

    // MARK: - Properties

    var id: UUID

    /// The editable instant, unaffected by changes to the time-display preference.
    var date: Date

    /// The time-display preference retained by mutable copies, but not immutable snapshots.
    var showTime: Bool

    /// The instant as `Any`; assignments must be `Date` values and leave `showTime` unchanged.
    ///
    /// Assigning an incompatible type traps.
    var value: Any {
        get {
            date
        }
        set {
            date = newValue as! Date
        }
    }

    override var description: String {
        DateAttribute(from: self).description
    }

    var localizedDescription: String {
        DateAttribute(from: self).localizedDescription
    }

    var accessibilityDescription: String {
        DateAttribute(from: self).accessibilityDescription
    }

}
