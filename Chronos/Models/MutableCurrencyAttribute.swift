//
//  MutableCurrencyAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutableCurrencyAttribute

/// An editable monetary attribute that can produce an immutable, archivable value.
@objc(MutableCurrencyAttribute)
class MutableCurrencyAttribute: NSObject, MutableBuiltinAttribute {

    // MARK: - Life cycle methods

    /// Copies an immutable attribute's monetary value and identifier for editing.
    convenience init(from immutable: CurrencyAttribute) {
        self.init(immutable.currency, id: immutable.id)
    }

    /// Creates a zero amount in the locale's currency, falling back to `USD`, with a new ID.
    convenience override init() {
        self.init(from: CurrencyAttribute())
    }

    /// Stores the initial monetary value and explicit identifier.
    required init(_ currency: Currency, id: UUID) {
        self.currency = currency
        self.id = id
    }

    /// Returns an immutable monetary attribute preserving the value and identifier.
    func copy(with zone: NSZone? = nil) -> Any {
        CurrencyAttribute(from: self)
    }

    /// Returns an independent editable copy with the same monetary value and identifier.
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        Self(currency, id: id)
    }

    // MARK: - Properties

    /// The editable identifier carried into copies of this attribute.
    var id: UUID

    /// The editable decimal amount and currency code.
    var currency: Currency

    /// The monetary value exposed through a type-erased editing interface.
    ///
    /// Assignments must contain a `Currency` value; other types trap.
    var value: Any {
        get {
            currency
        }
        set {
            currency = newValue as! Currency
        }
    }

    /// The current amount followed by its currency code.
    override var description: String {
        CurrencyAttribute(from: self).description
    }

    /// The display text provided by an immutable snapshot of the monetary value.
    var localizedDescription: String {
        CurrencyAttribute(from: self).localizedDescription
    }

    /// The accessibility text provided by an immutable snapshot of the monetary value.
    var accessibilityDescription: String {
        CurrencyAttribute(from: self).accessibilityDescription
    }

}
