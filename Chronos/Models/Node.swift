//
//  Node.swift
//  Chronos
//

import Foundation


// MARK: Node

/// A named entity in a parent hierarchy, ordered by its full path.
protocol Node: Entity, Item, Comparable {

    // MARK: - Static properties

    /// The delimiter between names in a node's path.
    static var pathSeparator: String { get }

    // MARK: - Properties

    /// The full path formed from ancestor names and this node's name.
    var path: String { get }

    /// The immediate ancestor, or `nil` for a root node.
    var parent: Self? { get set }

}

/// Default path construction and path-based ordering for hierarchical entities.
extension Node {

    // MARK: + pathSeparator

    /// Uses a slash to separate path components by default.
    static var pathSeparator: String {
        "/"
    }

    // MARK: + path

    /// Joins the parent's path and this node's name using the node type's separator.
    ///
    /// The parent chain must be acyclic because path construction is recursive.
    var path: String {
        [parent?.path, name].compacted().joined(separator: Self.pathSeparator)
    }

    // MARK: + Comparable

    /// Compares nodes lexicographically by their full paths.
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.path < rhs.path
    }

}

