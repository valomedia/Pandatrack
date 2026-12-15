//
//  Tree.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: Tree

/// A fetchable node whose parent and child relationships can be built from a path.
protocol Tree: Node, NSFetchRequestResult {

    // MARK: - Static methods

    /// Creates an unfiltered request for nodes of this concrete type.
    static func makeFetchRequest() -> NSFetchRequest<Self>

    // MARK: - Life cycle methods

    /// Inserts a named node into the context and assigns the supplied parent and children.
    ///
    /// A nil parent creates a root; nil children leave the initial relationship unchanged.
    init(_ moc: NSManagedObjectContext, name: String, parent: Self?, _ children: () -> Set<Self>?)

    // MARK: - Properties

    /// The containing node, or nil for a root; the hierarchy must remain acyclic.
    var parent: Self? { get set }

    /// The node's immediate descendants, with no sibling ordering implied.
    var children: Set<Self> { get set }

}

extension Tree {

    // MARK: + build

    /// Resolves a path from the roots, inserting missing nodes and returning the final node.
    ///
    /// Names are matched exactly using `pathSeparator`; empty components are not discarded.
    /// Root fetch failures are treated as missing nodes, and the context is not saved.
    static func build(_ moc: NSManagedObjectContext, fromPath path: String) -> Self {
        let fetchRequest = Self.makeFetchRequest()
        fetchRequest.predicate = NSPredicate(format: "parent == nil")
        return path.components(separatedBy: Self.pathSeparator).reduce { result, element in
            (try? (result?.children ?? Set(moc.fetch(fetchRequest))).first { $0.name == element })
                    ?? Self(moc, name: element, parent: result) { nil }
        }
    }

}
