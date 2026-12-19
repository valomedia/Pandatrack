//
//  PercentageAttribute.swift
//  Chronos
//

import Foundation


// MARK: PercentageAttribute

/// An immutable integer percentage attribute with keyed archiving and display formatting.
@objc(PercentageAttribute)
class PercentageAttribute: NSObject, BuiltinAttribute {

    /// The keyed-archive fields for a percentage attribute.
    enum Keys: String {
        /// The attribute's UUID field.
        case id
        /// The stored integer percentage field.
        case percentage
    }

    // MARK: - Static properties

    /// Declares support for the `NSSecureCoding` protocol.
    static var supportsSecureCoding = true

    // MARK: - Life cycle methods

    /// Copies a mutable attribute's percentage and identifier.
    convenience init(from mutable: MutablePercentageAttribute) {
        self.init(mutable.percentage, id: mutable.id)
    }

    /// Creates a zero-percent attribute with a new identifier.
    convenience override init() {
        self.init(0)
    }

    /// Stores an integer percentage with the supplied or newly generated identifier.
    ///
    /// The value is not clamped to a percentage range.
    required init(_ percentage: Int, id: UUID = UUID()) {
        self.percentage = percentage
        self.id = id
    }

    /// Restores the integer percentage and identifier from a keyed archive.
    ///
    /// An absent percentage decodes as zero; a missing or non-UUID identifier traps.
    required convenience init?(coder: NSCoder) {
        self.init(
                coder.decodeInteger(forKey: Keys.percentage.rawValue),
                id: coder.decodeObject(forKey: Keys.id.rawValue) as! UUID
        )
    }

    /// Archives the identifier and integer percentage.
    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: Keys.id.rawValue)
        coder.encode(percentage, forKey: Keys.percentage.rawValue)
    }

    /// Returns an immutable copy preserving the percentage and identifier.
    func copy(with zone:NSZone? = nil) -> Any {
        Self(percentage, id: id)
    }

    /// Returns an editable copy preserving the percentage and identifier.
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        MutablePercentageAttribute(from: self)
    }

    // MARK: - Properties

    /// The attribute's identifier, preserved when copying.
    let id: UUID

    /// The integer percentage value, stored without range validation.
    let percentage: Int

    /// The integer percentage exposed as `Any` for generic attribute handling.
    var value: Any {
        percentage
    }

    /// The stored integer followed by a percent sign.
    override var description: String {
        "\(percentage)%"
    }

    /// Text produced by the integer percent format style on iOS or Mac Catalyst 15 and later.
    ///
    /// Earlier systems use the integer followed by a percent sign.
    var localizedDescription: String {
        if #available(macCatalyst 15.0, iOS 15.0, *) {
            return percentage.formatted(.percent)
        } else {
            // Fallback on earlier versions
            return description
        }
    }

    /// The localized display text reused for assistive technologies.
    var accessibilityDescription: String {
        localizedDescription
    }

}
