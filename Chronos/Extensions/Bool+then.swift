//
//  Bool+then.swift
//  Chronos
//

import Foundation

/// Conditionally includes the right-hand value when the left-hand Boolean is true.
///
/// Unlike a short-circuiting operator, both operands are evaluated.
///
infix operator .!!


// MARK: Bool

extension Bool {

    // MARK: + then

    /// Returns `value` when this Boolean is true, or `nil` when it is false.
    ///
    /// The argument is evaluated regardless of this Boolean's value.
    ///
    func then<Value>(_ value: Value) -> Value? {
        self ? value : nil
    }

    /// Passes through an optional value when true, or returns `nil` when false.
    ///
    /// Does not add another optional layer or defer evaluation of the argument.
    ///
    func then<Value>(_ value: Value?) -> Value? {
        self ? value : nil
    }

}

/// Returns `right` when `left` is true, otherwise `nil`, evaluating both operands eagerly.
///
func .!!<Value>(left: Bool, right: Value) -> Value? {
    left.then(right)
}

/// Passes through optional `right` when `left` is true, otherwise returns `nil`.
///
/// Evaluates both operands eagerly without adding another optional layer.
///
func .!!<Value>(left: Bool, right: Value?) -> Value? {
    left.then(right)
}
