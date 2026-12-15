//
//  Sequence+reduce.swift
//  Chronos
//

import Foundation


// MARK: Sequence

extension Sequence {

    // MARK: + reduce

    /// Reduces a nonempty sequence with `nil` as the first accumulated value.
    ///
    /// Later calls receive the preceding result, and errors from the closure are propagated.
    ///
    /// - Parameter nextPartialResult: Combines the optional accumulated result with the next element.
    /// - Returns: The result of the final closure call.
    /// - Precondition: The sequence must contain at least one element; an empty sequence traps.
    ///
    @inlinable
    public func reduce<Result>(
            _ nextPartialResult: (_ partialResult: Result?, Self.Element) throws -> Result
    ) rethrows -> Result {
        try self.reduce(nil, nextPartialResult)!
    }

}
