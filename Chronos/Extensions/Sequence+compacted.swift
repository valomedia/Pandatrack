//
//  Sequence+compacted.swift
//  Chronos
//

import Foundation


extension Sequence {

    /// Removes `nil` elements and returns the unwrapped values in iteration order.
    ///
    @inlinable func compacted<Unwrapped>() -> [Unwrapped] where Element == Unwrapped? {
        self.compactMap { $0 }
    }

}