//
//  Currency.swift
//  Chronos
//

import Foundation


// MARK: Currency

/// A decimal monetary amount paired with a currency identifier, without conversion or rounding.
struct Currency: Codable, CustomStringConvertible {

    // MARK: Life cycle methods

    /// Stores an amount and currency code without validating either value.
    ///
    /// The code defaults to the current locale's currency, falling back to USD.
    init(_ amount: Decimal, code: String = Locale.current.currency?.identifier ?? "USD") {
        self.amount = amount
        self.code = code
    }

    /// Creates a zero amount using the current locale's currency, or USD as a fallback.
    init() {
        self.init(0)
    }

    // MARK: Properties

    /// The currency identifier associated with the amount, typically an ISO 4217 code.
    let code: String

    /// The unrounded decimal amount in the specified currency.
    let amount: Decimal

    /// The decimal amount followed by its code, rather than localized currency formatting.
    var description: String {
        "\(amount) \(code)"
    }

}
