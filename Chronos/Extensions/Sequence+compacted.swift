//
//  Sequence+compacted.swift
//  Chronos
//

import Foundation


extension Sequence {

    /// Returns the non-`nil` elements unwrapped in their original iteration order.
    @inlinable func compacted<Unwrapped>() -> [Unwrapped] where Element == Unwrapped? {
        self.compactMap { $0 }
    }

}