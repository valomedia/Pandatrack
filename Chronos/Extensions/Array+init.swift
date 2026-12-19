//
//  Array+init.swift
//  Chronos
//

import Foundation


// MARK: Array

// MARK: + init

extension Array {

    /// Collects a starting element and each successor reached through an optional key path.
    ///
    /// Traversal includes `value` and stops at the first `nil` successor.
    /// - Parameters:
    ///   - value: The first element to append.
    ///   - keyPath: The link to the next element in the chain.
    /// - Precondition: The chain must terminate; cycles are not detected.
    init(collecting value: Element, using keyPath: KeyPath<Element, Element?>) {
        self.init()
        var element: Element? = value
        while (element != nil) {
            self.append(element!)
            element = element![keyPath: keyPath]
        }
    }

}
