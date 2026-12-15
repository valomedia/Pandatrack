//
//  Array+init.swift
//  Chronos
//

import Foundation


// MARK: Array

// MARK: + init

extension Array {

    /// Collects a linked chain in traversal order, starting with the supplied value.
    ///
    /// Follows `keyPath` until it produces `nil`, including the initial value in the result.
    /// The chain must terminate; cycles are not detected.
    ///
    init(collecting value: Element, using keyPath: KeyPath<Element, Element?>) {
        self.init()
        var element: Element? = value
        while (element != nil) {
            self.append(element!)
            element = element![keyPath: keyPath]
        }
    }

}
