//
//  Bool+then.swift
//  Chronos
//

import Foundation

/// Selects a value only when the left-hand Boolean is `true`.
infix operator .!!


// MARK: Bool

extension Bool {

    // MARK: + then

    /// Returns the supplied value when `true`, or `nil` when `false`.
    ///
    /// The argument is evaluated before this method is called.
    func then<Value>(_ value: Value) -> Value? {
        self ? value : nil
    }

    /// Preserves the supplied optional when `true`, or returns `nil` when `false`.
    ///
    /// The argument is evaluated before this method is called.
    func then<Value>(_ value: Value?) -> Value? {
        self ? value : nil
    }

}

/// Returns `right` when `left` is `true`, or `nil` otherwise.
///
/// Both operands are evaluated; this operator does not short-circuit.
func .!!<Value>(left: Bool, right: Value) -> Value? {
    left.then(right)
}

/// Preserves the optional `right` when `left` is `true`, or returns `nil` otherwise.
///
/// Both operands are evaluated; this operator does not short-circuit.
func .!!<Value>(left: Bool, right: Value?) -> Value? {
    left.then(right)
}
