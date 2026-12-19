//
//  DateAttribute.swift
//  Chronos
//

import Foundation


// MARK: DateAttribute

/// An immutable date attribute with optional time display and accessibility formatting.
@objc(DateAttribute)
class DateAttribute: NSObject, BuiltinAttribute {

    /// The keyed-archive fields for a date attribute.
    enum Keys: String {
        /// The attribute's UUID field.
        case id
        /// The stored date field.
        case date
        /// The flag controlling time display.
        case showTime
    }

    // MARK: - Static properties

    /// Declares support for the `NSSecureCoding` protocol.
    static let supportsSecureCoding = true

    // MARK: - Life cycle methods

    /// Copies the mutable attribute's date and ID with time display disabled.
    ///
    /// The mutable attribute's `showTime` setting is not forwarded by this initializer.
    convenience init(from mutable: MutableDateAttribute) {
        self.init(mutable.date, id: mutable.id)
    }

    /// Creates an attribute for the current date with a new ID and time display disabled.
    convenience override init() {
        self.init(Date())
    }

    /// Stores a date and configures short display and long accessibility date formatters.
    ///
    /// `showTime` enables the corresponding time styles without altering the stored date.
    /// A new identifier is generated unless one is supplied.
    required init(_ date: Date, showTime: Bool = false, id: UUID = UUID()) {
        self.date = date
        self.showTime = showTime
        self.id = id

        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = showTime ? .short : .none
        self.formatter = formatter

        let accessibilityFormatter = DateFormatter()
        accessibilityFormatter.dateStyle = .long
        accessibilityFormatter.timeStyle = showTime ? .long : .none
        self.accessibilityFormatter = accessibilityFormatter
    }

    /// Restores the date, time-display flag, and identifier from a keyed archive.
    ///
    /// The date and ID must decode to their expected types or decoding traps.
    /// An absent time-display flag decodes as `false`.
    required convenience init?(coder: NSCoder) {
        self.init(
                coder.decodeObject(forKey: Keys.date.rawValue) as! Date,
                showTime: coder.decodeBool(forKey: Keys.showTime.rawValue),
                id: coder.decodeObject(forKey: Keys.id.rawValue) as! UUID
        )
    }

    /// Archives the identifier, date, and time-display flag.
    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: Keys.id.rawValue)
        coder.encode(date, forKey: Keys.date.rawValue)
        coder.encode(showTime, forKey: Keys.showTime.rawValue)
    }

    /// Returns an immutable copy preserving the date, time-display flag, and identifier.
    func copy(with zone: NSZone? = nil) -> Any {
        Self(date, showTime: showTime, id: id)
    }

    /// Returns an editable copy preserving the date, time-display flag, and identifier.
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        MutableDateAttribute(from: self)
    }

    // MARK: Properties

    /// The attribute's identifier, preserved when copying.
    let id: UUID

    /// The stored instant, independent of whether its time is displayed.
    let date: Date

    /// Whether display and accessibility text include a time component.
    let showTime: Bool

    /// The stored date exposed as `Any`, without the time-display flag.
    var value: Any {
        date
    }

    /// Foundation's general-purpose textual description of the stored date.
    override var description: String {
        date.description
    }

    /// A short localized date, including a short time when `showTime` is enabled.
    var localizedDescription: String {
        formatter.string(from: date)
    }

    /// A long localized date, including a long time when `showTime` is enabled.
    var accessibilityDescription: String {
        accessibilityFormatter.string(from: date)
    }

    private let formatter: DateFormatter
    private let accessibilityFormatter: DateFormatter

}
