//
//  CurrencyAttribute.swift
//  Chronos
//

import Foundation


// MARK: CurrencyAttribute

/// An immutable, identified monetary value used by project attributes.
@objc(CurrencyAttribute)
class CurrencyAttribute: NSObject, BuiltinAttribute {

    /// Stable keyed-archive field names shared by encoding and decoding.
    enum Keys: String {
        /// The UUID retained across archived and copied representations.
        case id
        /// The monetary amount and its currency identifier.
        case currency
    }

    // MARK: - Static properties

    static let supportsSecureCoding = true

    // MARK: - Life cycle methods

    /// Captures the mutable attribute's current monetary value while preserving its identity.
    convenience init(from mutable: MutableCurrencyAttribute) {
        self.init(mutable.currency, id: mutable.id)
    }

    /// Creates a new identity with a zero amount in the locale's currency, or USD as a fallback.
    convenience override init() {
        self.init(Currency())
    }

    /// Stores a monetary value unchanged, generating an identity unless one is supplied.
    required init(_ currency: Currency, id: UUID = UUID()) {
        self.currency = currency
        self.id = id
    }

    required convenience init?(coder: NSCoder) {
        self.init(
                coder.decodeObject(forKey: Keys.currency.rawValue) as! Currency,
                id: coder.decodeObject(forKey: Keys.id.rawValue) as! UUID
        )
    }

    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: Keys.id.rawValue)
        coder.encode(currency, forKey: Keys.currency.rawValue)
    }

    func copy(with zone: NSZone? = nil) -> Any {
        Self(currency, id: id)
    }

    func mutableCopy(with zone: NSZone? = nil) -> Any {
        MutableCurrencyAttribute(from: self)
    }

    // MARK: - Properties

    let id: UUID

    /// The amount and currency code, preserved without conversion or locale-specific rounding.
    let currency: Currency

    var value: Any {
        currency
    }

    override var description: String {
        currency.description
    }

    var localizedDescription: String {
        description
    }

    var accessibilityDescription: String {
        localizedDescription
    }

}
