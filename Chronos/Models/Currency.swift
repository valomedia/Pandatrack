//
//  Currency.swift
//  Chronos
//

import Foundation


// MARK: Currency

/// A decimal monetary amount paired with a currency code.
struct Currency: Codable, CustomStringConvertible {

    // MARK: Life cycle methods

    /// Creates an amount using the supplied code or the current locale's currency.
    ///
    /// The default code falls back to `USD` when the locale has no currency identifier.
    /// The amount and code are stored without validation or currency conversion.
    init(_ amount: Decimal, code: String = Locale.current.currency?.identifier ?? "USD") {
        self.amount = amount
        self.code = code
    }

    /// Creates a zero amount in the current locale's currency, falling back to `USD`.
    init() {
        self.init(0)
    }

    // MARK: Properties

    /// The currency identifier supplied for the amount, such as `USD`.
    let code: String

    /// The monetary amount stored with decimal precision.
    let amount: Decimal

    /// The amount followed by its currency code, without localized currency formatting.
    var description: String {
        "\(amount) \(code)"
    }

}
