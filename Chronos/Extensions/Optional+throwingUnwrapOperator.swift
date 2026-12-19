//
//  Optional+throwingUnwrapOperator.swift
//  Chronos
//

import Foundation

/// Unwraps an optional or throws when it is `nil`.
postfix operator .!?


// MARK: Optional

extension Optional {

    // MARK: + throwingUnwrapOperator

    /// Returns the wrapped value or throws `UnwrapError` when the optional is `nil`.
    ///
    /// - Parameter optional: The value to unwrap.
    /// - Returns: The non-optional wrapped value.
    /// - Throws: `UnwrapError` if no value is present.
    static postfix func .!?(_ optional: Optional) throws -> Wrapped {
        guard let wrapped = optional else { throw UnwrapError() }
        return wrapped
    }

    // MARK: + UnwrapError

    /// Indicates that the throwing unwrap operator was applied to `nil`.
    struct UnwrapError: Error {}

}
