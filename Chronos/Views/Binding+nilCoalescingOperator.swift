//
//  Binding+nilCoalescingOperator.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Binding

extension Binding {

    // MARK: + nilCoalescingOperator

    /// Supplies a fallback when reading an optional binding and writes through to that binding.
    ///
    /// The fallback is evaluated only when the source is `nil`.
    /// Reading it does not replace the source value; writes store a non-optional value in `left`.
    static func ??<Type>(left: Binding<Value>, right: @escaping @autoclosure () -> Type) -> Binding<Type>
            where Value == Type? {
        Binding<Type>(get: { left.wrappedValue ?? right() }, set: { newValue in left.wrappedValue = newValue })
    }

}
