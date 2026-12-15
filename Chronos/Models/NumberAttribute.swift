//
//  NumberAttribute.swift
//  Chronos
//

import Foundation


// MARK: NumberAttribute

/// An immutable, identified floating-point value with locale-aware display formatting.
@objc(NumberAttribute)
class NumberAttribute: NSObject, BuiltinAttribute {

    /// Stable keyed-archive field names shared by encoding and decoding.
    enum Keys: String {
        /// The UUID retained across archived and copied representations.
        case id
        /// The stored floating-point payload, before display formatting.
        case number
    }

    // MARK: - Static properties

    static let supportsSecureCoding = true

    // MARK: - Life cycle methods

    /// Captures the mutable attribute's current number while preserving its identity.
    convenience init(from mutable: MutableNumberAttribute) {
        self.init(mutable.number, id: mutable.id)
    }

    /// Creates a zero-valued number attribute with a new identity.
    convenience override init() {
        self.init(0)
    }

    /// Stores a number without rounding or validation, generating an identity by default.
    required init(_ number: Double, id: UUID = UUID()) {
        self.number = number
        self.id = id
    }

    required convenience init?(coder: NSCoder) {
        self.init(
                coder.decodeObject(forKey: Keys.number.rawValue) as! Double,
                id: coder.decodeObject(forKey: Keys.id.rawValue) as! UUID
        )
    }

    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: Keys.id.rawValue)
        coder.encode(number, forKey: Keys.number.rawValue)
    }

    func copy(with zone: NSZone? = nil) -> Any {
        Self(number, id: id)
    }

    func mutableCopy(with zone: NSZone? = nil) -> Any {
        MutableNumberAttribute(from: self)
    }

    // MARK: - Properties

    let id: UUID

    /// The unrounded floating-point payload used by plain and localized descriptions.
    let number: Double

    var value: Any {
        number
    }

    override var description: String {
        number.description
    }

    var localizedDescription: String {
        if #available(macCatalyst 15.0, iOS 15.0, *) {
            return number.formatted(.number)
        } else {
            // Fallback on earlier versions
            return description
        }
    }

    var accessibilityDescription: String {
        localizedDescription
    }

}
