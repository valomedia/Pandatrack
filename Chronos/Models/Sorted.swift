//
//  Sorted.swift
//  Chronos
//

import Foundation


// MARK: Sorted

/// Stores a collection unchanged and exposes an ascending, key-path-sorted projection.
///
/// The projection is sorted afresh on each access rather than cached.
/// Collection operations also use that projection, so repeated access repeats the sorting work.
@propertyWrapper class Sorted<Element, Key: Comparable>: RandomAccessCollection {
    /// The index type used by the type-erased sorted projection.
    typealias Index = AnyRandomAccessCollection<Element>.Index
    /// The collection of valid indices in the sorted projection.
    typealias Indices = AnyRandomAccessCollection<Element>.Indices
    /// The element type shared by the stored and projected collections.
    typealias Element = AnyRandomAccessCollection<Element>.Element
    /// The slice type returned when subscripting a range of sorted elements.
    typealias SubSequence = AnyRandomAccessCollection<Element>.SubSequence

    // MARK: - Life cycle methods

    /// Stores the supplied collection and sort key, using an empty collection for `nil`.
    init(_ wrappedValue: AnyCollection<Element>? = nil, by keyPath: KeyPath<Element, Key>) {
        self.wrappedValue = wrappedValue ?? AnyCollection([])
        self.keyPath = keyPath
    }

    /// Initializes property-wrapper storage with a collection and an ascending sort key.
    convenience init(wrappedValue: AnyCollection<Element>, by keyPath: KeyPath<Element, Key>) {
        self.init(wrappedValue, by: keyPath)
    }

    // MARK: - Properties

    /// The comparable element property used for ascending ordering.
    var keyPath: KeyPath<Element, Key>

    /// The source collection in its original order, unaffected by sorting the projection.
    var wrappedValue: AnyCollection<Element>

    /// A newly sorted, type-erased random-access snapshot of the source collection.
    var projectedValue: AnyRandomAccessCollection<Element> {
        AnyRandomAccessCollection(wrappedValue.sorted(by: keyPath))
    }

    /// The valid indices of a freshly sorted projection.
    var indices: Indices { projectedValue.indices }
    /// The sorted projection's first position, or its end when empty.
    var startIndex: Index { projectedValue.startIndex }
    /// The position immediately after the sorted projection's last element.
    var endIndex: Index { projectedValue.endIndex }

    // MARK: - Methods

    /// Returns the element at a valid index in the freshly sorted projection.
    subscript(position: Index) -> Element { projectedValue[position] }
    /// Returns the elements within a valid range in the freshly sorted projection.
    subscript(bounds: Range<Index>) -> SubSequence { projectedValue[bounds] }

    /// Returns the preceding sorted position; `i` must be after `startIndex`.
    func index(before i: Index) -> Index { projectedValue.index(before: i) }
    /// Returns the following sorted position; `i` must be before `endIndex`.
    func index(after i: Index) -> Index { projectedValue.index(after: i) }

}

/// Convenience construction when elements themselves provide the sort order.
extension Sorted where Element == Key {

    /// Sorts comparable elements by their own values, using an empty collection for `nil`.
    convenience init(_ wrappedValue: AnyCollection<Element>? = nil) {
        self.init(wrappedValue, by: \.self)
    }

    /// Initializes property-wrapper storage using the elements' natural ascending order.
    convenience init(wrappedValue: AnyCollection<Element>) {
        self.init(wrappedValue)
    }

}
