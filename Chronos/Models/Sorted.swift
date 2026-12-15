//
//  Sorted.swift
//  Chronos
//

import Foundation


// MARK: Sorted

/// Retains a source collection while projecting its elements in ascending key-path order.
///
/// The source is not reordered; each projection and collection operation sorts it again.
/// Random-access conformance therefore does not imply constant-time access through this wrapper.
@propertyWrapper class Sorted<Element, Key: Comparable>: RandomAccessCollection {
    /// The type-erased index used by the freshly sorted projection.
    typealias Index = AnyRandomAccessCollection<Element>.Index
    /// The index collection supplied by the sorted projection.
    typealias Indices = AnyRandomAccessCollection<Element>.Indices
    /// The source element type, preserved by the sorted projection.
    typealias Element = AnyRandomAccessCollection<Element>.Element
    /// A slice of the sorted projection with its original indices.
    typealias SubSequence = AnyRandomAccessCollection<Element>.SubSequence

    // MARK: - Life cycle methods

    /// Stores a source and sort key, using an empty collection when the source is nil.
    init(_ wrappedValue: AnyCollection<Element>? = nil, by keyPath: KeyPath<Element, Key>) {
        self.wrappedValue = wrappedValue ?? AnyCollection([])
        self.keyPath = keyPath
    }

    /// Wraps a property's initial collection with ascending ordering by the supplied key path.
    convenience init(wrappedValue: AnyCollection<Element>, by keyPath: KeyPath<Element, Key>) {
        self.init(wrappedValue, by: keyPath)
    }

    // MARK: - Properties

    /// The key used for ascending ordering; changes take effect on the next projection.
    var keyPath: KeyPath<Element, Key>

    /// The source collection in its original order, independent of the sorted projection.
    var wrappedValue: AnyCollection<Element>

    /// A newly sorted snapshot of the current source, available through the property's `$` syntax.
    var projectedValue: AnyRandomAccessCollection<Element> {
        AnyRandomAccessCollection(wrappedValue.sorted(by: keyPath))
    }

    /// The valid indices of a newly computed sorted projection.
    var indices: Indices { projectedValue.indices }
    /// The first sorted position, equal to `endIndex` when the source is empty.
    var startIndex: Index { projectedValue.startIndex }
    /// The position after the last sorted element, which cannot be subscripted.
    var endIndex: Index { projectedValue.endIndex }

    // MARK: - Methods

    /// Returns the element at a valid sorted position after recomputing the projection.
    subscript(position: Index) -> Element { projectedValue[position] }
    /// Returns the requested slice after recomputing the projection; bounds must be valid.
    subscript(bounds: Range<Index>) -> SubSequence { projectedValue[bounds] }

    /// Returns the preceding sorted index; `i` must be greater than `startIndex`.
    func index(before i: Index) -> Index { projectedValue.index(before: i) }
    /// Returns the following sorted index; `i` must be less than `endIndex`.
    func index(after i: Index) -> Index { projectedValue.index(after: i) }

}

extension Sorted where Element == Key {

    /// Sorts comparable elements by their own values, using an empty source for nil.
    convenience init(_ wrappedValue: AnyCollection<Element>? = nil) {
        self.init(wrappedValue, by: \.self)
    }

    /// Wraps a property's initial collection using the elements' natural ascending order.
    convenience init(wrappedValue: AnyCollection<Element>) {
        self.init(wrappedValue)
    }

}
