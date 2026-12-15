//
//  PercentageAttribute.swift
//  Chronos
//

import Foundation


// MARK: PercentageAttribute

/// An immutable, identified integer percentage with plain and localized text representations.
@objc(PercentageAttribute)
class PercentageAttribute: NSObject, BuiltinAttribute {

    /// Stable keyed-archive field names shared by encoding and decoding.
    enum Keys: String {
        /// The UUID retained across archived and copied representations.
        case id
        /// The integer percentage payload, without a percent sign.
        case percentage
    }

    // MARK: - Static properties

    static var supportsSecureCoding = true

    // MARK: - Life cycle methods

    /// Captures the mutable attribute's current percentage while preserving its identity.
    convenience init(from mutable: MutablePercentageAttribute) {
        self.init(mutable.percentage, id: mutable.id)
    }

    /// Creates a zero-percent attribute with a new identity.
    convenience override init() {
        self.init(0)
    }

    /// Stores an integer percentage unchanged, generating an identity unless one is supplied.
    ///
    /// Values are not clamped to the 0...100 range.
    required init(_ percentage: Int, id: UUID = UUID()) {
        self.percentage = percentage
        self.id = id
    }

    required convenience init?(coder: NSCoder) {
        self.init(
                coder.decodeInteger(forKey: Keys.percentage.rawValue),
                id: coder.decodeObject(forKey: Keys.id.rawValue) as! UUID
        )
    }

    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: Keys.id.rawValue)
        coder.encode(percentage, forKey: Keys.percentage.rawValue)
    }

    func copy(with zone:NSZone? = nil) -> Any {
        Self(percentage, id: id)
    }

    func mutableCopy(with zone: NSZone? = nil) -> Any {
        MutablePercentageAttribute(from: self)
    }

    // MARK: - Properties

    let id: UUID

    /// The integer displayed with a percent sign; this type does not enforce percentage bounds.
    let percentage: Int

    var value: Any {
        percentage
    }

    override var description: String {
        "\(percentage)%"
    }

    var localizedDescription: String {
        if #available(macCatalyst 15.0, iOS 15.0, *) {
            return percentage.formatted(.percent)
        } else {
            // Fallback on earlier versions
            return description
        }
    }

    var accessibilityDescription: String {
        localizedDescription
    }

}
