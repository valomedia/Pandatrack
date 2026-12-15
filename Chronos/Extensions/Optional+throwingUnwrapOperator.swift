//
//  Optional+throwingUnwrapOperator.swift
//  Chronos
//

import Foundation

/// Unwraps an optional or throws its `UnwrapError` instead of trapping on `nil`.
///
postfix operator .!?


// MARK: Optional

extension Optional {

    // MARK: + throwingUnwrapOperator

    /// Returns the wrapped value, throwing `UnwrapError` when the optional is `nil`.
    ///
    static postfix func .!?(_ optional: Optional) throws -> Wrapped {
        guard let wrapped = optional else { throw UnwrapError() }
        return wrapped
    }

    // MARK: + UnwrapError

    /// Signals that the throwing unwrap operator was applied to `nil`.
    ///
    struct UnwrapError: Error {}

}
