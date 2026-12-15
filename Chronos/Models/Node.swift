//
//  Node.swift
//  Chronos
//

import Foundation


// MARK: Node

/// A named persisted node ordered by its full path through an acyclic parent hierarchy.
protocol Node: Entity, Item, Comparable {

    // MARK: - Static properties

    /// The delimiter between ancestor names in a node's path.
    static var pathSeparator: String { get }

    // MARK: - Properties

    /// The ancestor names and this node's name joined by the type's path separator.
    var path: String { get }

    /// The containing node, or nil for a root; assignments must not introduce a cycle.
    var parent: Self? { get set }

}

extension Node {

    // MARK: + pathSeparator

    /// Uses a slash between names unless the conforming type supplies another separator.
    static var pathSeparator: String {
        "/"
    }

    // MARK: + path

    /// Builds the path recursively without adding a leading separator or escaping names.
    var path: String {
        [parent?.path, name].compacted().joined(separator: Self.pathSeparator)
    }

    // MARK: + Comparable

    /// Orders nodes lexicographically by their full paths, not by object identity.
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.path < rhs.path
    }

}

