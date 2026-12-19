//
//  Sequence+sorted.swift
//  Chronos
//

import Foundation


// MARK: Sequence

extension Sequence {

    // MARK: + sorted

    /// Returns the elements sorted in ascending order by the value at the supplied key path.
    ///
    /// - Parameter keyPath: The comparable property used to order the elements.
    func sorted<T: Comparable>(by keyPath: KeyPath<Element, T>) -> [Element] {
        sorted { $0[keyPath: keyPath] < $1[keyPath: keyPath] }
    }

}
