//
//  Binding+nilCoalescingOperator.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Binding

extension Binding {

    // MARK: + nilCoalescingOperator

    /// Reads a fallback when an optional binding is nil and writes through to that binding.
    ///
    /// The fallback is evaluated on each nil read without storing it in the source.
    /// Every write stores a nonnil value.
    static func ??<Type>(left: Binding<Value>, right: @escaping @autoclosure () -> Type) -> Binding<Type>
            where Value == Type? {
        Binding<Type>(get: { left.wrappedValue ?? right() }, set: { newValue in left.wrappedValue = newValue })
    }

}
