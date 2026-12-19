//
//  CurrencyAttribute.swift
//  Chronos
//

import Foundation


// MARK: CurrencyAttribute

/// An immutable monetary attribute with copyable identity and keyed-archive support.
@objc(CurrencyAttribute)
class CurrencyAttribute: NSObject, BuiltinAttribute {

    /// The keyed-archive fields for a currency attribute.
    enum Keys: String {
        /// The attribute's UUID field.
        case id
        /// The monetary amount and currency code field.
        case currency
    }

    // MARK: - Static properties

    /// Declares support for the `NSSecureCoding` protocol.
    static let supportsSecureCoding = true

    // MARK: - Life cycle methods

    /// Copies a mutable attribute's monetary value and identifier.
    convenience init(from mutable: MutableCurrencyAttribute) {
        self.init(mutable.currency, id: mutable.id)
    }

    /// Creates a zero amount in the locale's currency, falling back to `USD`, with a new ID.
    convenience override init() {
        self.init(Currency())
    }

    /// Stores a monetary value with the supplied identifier, generating an ID by default.
    required init(_ currency: Currency, id: UUID = UUID()) {
        self.currency = currency
        self.id = id
    }

    /// Restores the monetary value and identifier from a keyed archive.
    ///
    /// Both fields must decode to their expected types; missing or mismatched values trap.
    required convenience init?(coder: NSCoder) {
        self.init(
                coder.decodeObject(forKey: Keys.currency.rawValue) as! Currency,
                id: coder.decodeObject(forKey: Keys.id.rawValue) as! UUID
        )
    }

    /// Encodes the identifier and monetary value under their archive keys.
    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: Keys.id.rawValue)
        coder.encode(currency, forKey: Keys.currency.rawValue)
    }

    /// Returns an immutable copy preserving the monetary value and identifier.
    func copy(with zone: NSZone? = nil) -> Any {
        Self(currency, id: id)
    }

    /// Returns an editable copy preserving the monetary value and identifier.
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        MutableCurrencyAttribute(from: self)
    }

    // MARK: - Properties

    /// The attribute's identifier, shared with copies made from this value.
    let id: UUID

    /// The decimal amount and currency code stored by this attribute.
    let currency: Currency

    /// The monetary value exposed as `Any` for generic attribute handling.
    var value: Any {
        currency
    }

    /// The amount followed by its currency code.
    override var description: String {
        currency.description
    }

    /// The amount-and-code description, without additional locale-specific formatting.
    var localizedDescription: String {
        description
    }

    /// The same amount-and-code text used for display.
    var accessibilityDescription: String {
        localizedDescription
    }

}
