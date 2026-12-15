//
//  DateAttribute.swift
//  Chronos
//

import Foundation


// MARK: DateAttribute

/// An immutable, identified date with separate short display and long accessibility formats.
@objc(DateAttribute)
class DateAttribute: NSObject, BuiltinAttribute {

    /// Stable keyed-archive field names shared by encoding and decoding.
    enum Keys: String {
        /// The UUID retained across archived and copied representations.
        case id
        /// The stored point in time, independent of its display format.
        case date
        /// Whether localized descriptions include a time component.
        case showTime
    }

    // MARK: - Static properties

    static let supportsSecureCoding = true

    // MARK: - Life cycle methods

    /// Captures the mutable date and identity using date-only display.
    ///
    /// The mutable attribute's `showTime` setting is not copied; it defaults to false.
    convenience init(from mutable: MutableDateAttribute) {
        self.init(mutable.date, id: mutable.id)
    }

    /// Creates a date-only attribute for the current instant with a new identity.
    convenience override init() {
        self.init(Date())
    }

    /// Stores an instant and configures localized formatters, generating an identity by default.
    ///
    /// `showTime` includes short time in display text and long time in accessibility text.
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

    required convenience init?(coder: NSCoder) {
        self.init(
                coder.decodeObject(forKey: Keys.date.rawValue) as! Date,
                showTime: coder.decodeBool(forKey: Keys.showTime.rawValue),
                id: coder.decodeObject(forKey: Keys.id.rawValue) as! UUID
        )
    }

    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: Keys.id.rawValue)
        coder.encode(date, forKey: Keys.date.rawValue)
        coder.encode(showTime, forKey: Keys.showTime.rawValue)
    }

    func copy(with zone: NSZone? = nil) -> Any {
        Self(date, showTime: showTime, id: id)
    }

    func mutableCopy(with zone: NSZone? = nil) -> Any {
        MutableDateAttribute(from: self)
    }

    // MARK: Properties

    let id: UUID

    /// The stored instant; hiding the time in descriptions does not alter this value.
    let date: Date

    /// Whether the localized display and accessibility formats include time as well as date.
    let showTime: Bool

    var value: Any {
        date
    }

    override var description: String {
        date.description
    }

    var localizedDescription: String {
        formatter.string(from: date)
    }

    var accessibilityDescription: String {
        accessibilityFormatter.string(from: date)
    }

    private let formatter: DateFormatter
    private let accessibilityFormatter: DateFormatter

}
