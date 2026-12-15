//
//  MutableCurrencyAttribute.swift
//  Chronos
//

import Foundation


// MARK: MutableCurrencyAttribute

/// An editable monetary attribute that can produce immutable snapshots with the same identity.
@objc(MutableCurrencyAttribute)
class MutableCurrencyAttribute: NSObject, MutableBuiltinAttribute {

    // MARK: - Life cycle methods

    /// Starts an editable copy with the immutable attribute's amount, currency code, and identity.
    convenience init(from immutable: CurrencyAttribute) {
        self.init(immutable.currency, id: immutable.id)
    }

    convenience override init() {
        self.init(from: CurrencyAttribute())
    }

    /// Stores a monetary value and caller-supplied identity without conversion or validation.
    required init(_ currency: Currency, id: UUID) {
        self.currency = currency
        self.id = id
    }

    func copy(with zone: NSZone? = nil) -> Any {
        CurrencyAttribute(from: self)
    }

    func mutableCopy(with zone: NSZone? = nil) -> Any {
        Self(currency, id: id)
    }

    // MARK: - Properties

    var id: UUID

    /// The editable amount and currency code, replaced together as a value.
    var currency: Currency

    /// The monetary payload as `Any`; assigning anything other than `Currency` traps.
    var value: Any {
        get {
            currency
        }
        set {
            currency = newValue as! Currency
        }
    }

    override var description: String {
        CurrencyAttribute(from: self).description
    }

    var localizedDescription: String {
        CurrencyAttribute(from: self).localizedDescription
    }

    var accessibilityDescription: String {
        CurrencyAttribute(from: self).accessibilityDescription
    }

}
