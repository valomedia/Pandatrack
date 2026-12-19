//
//  Bool+else.swift
//  Chronos
//

import Foundation


// MARK: Bool

extension Bool {

    // MARK: + else

    /// Returns the supplied value when `false`, or `nil` when `true`.
    ///
    /// The argument is evaluated before this method is called.
    func `else`<Value>(_ value: Value) -> Value? {
        self ? nil : value
    }

    /// Preserves the supplied optional when `false`, or returns `nil` when `true`.
    ///
    /// The argument is evaluated before this method is called.
    func `else`<Value>(_ value: Value?) -> Value? {
        self ? nil : value
    }

}
