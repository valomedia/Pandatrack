//
//  Bool+else.swift
//  Chronos
//

import Foundation


// MARK: Bool

extension Bool {

    // MARK: + else

    /// Returns `value` when this Boolean is false, or `nil` when it is true.
    ///
    /// The argument is evaluated regardless of this Boolean's value.
    ///
    func `else`<Value>(_ value: Value) -> Value? {
        self ? nil : value
    }

    /// Passes through an optional value when false, or returns `nil` when true.
    ///
    /// Does not add another optional layer or defer evaluation of the argument.
    ///
    func `else`<Value>(_ value: Value?) -> Value? {
        self ? nil : value
    }

}
