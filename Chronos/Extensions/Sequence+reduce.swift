//
//  Sequence+reduce.swift
//  Chronos
//

import Foundation


// MARK: Sequence

extension Sequence {

    // MARK: + reduce

    /// Reduces a nonempty sequence using `nil` as the first partial result.
    ///
    /// Each subsequent invocation receives the result returned for the preceding element.
    /// - Parameter nextPartialResult: Combines the optional partial result with the next element.
    /// - Returns: The result produced for the last element.
    /// - Throws: Any error thrown by `nextPartialResult`.
    /// - Precondition: The sequence must not be empty; an empty sequence traps when unwrapping the result.
    @inlinable
    public func reduce<Result>(
            _ nextPartialResult: (_ partialResult: Result?, Self.Element) throws -> Result
    ) rethrows -> Result {
        try self.reduce(nil, nextPartialResult)!
    }

}
