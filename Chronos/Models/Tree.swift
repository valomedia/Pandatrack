//
//  Tree.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: Tree

/// A fetchable hierarchy whose nodes can be inserted with parent and child relationships.
protocol Tree: Node, NSFetchRequestResult {

    // MARK: - Static methods

    /// Creates a fetch request returning nodes of this concrete tree type.
    static func makeFetchRequest() -> NSFetchRequest<Self>

    // MARK: - Life cycle methods

    /// Inserts a named node into the context and applies the supplied parent and children.
    ///
    /// The children closure may return `nil` when there are no children to assign.
    init(_ moc: NSManagedObjectContext, name: String, parent: Self?, _ children: () -> Set<Self>?)

    // MARK: - Properties

    /// The immediate ancestor, or `nil` when the node is a root.
    var parent: Self? { get set }

    /// The node's immediate children, without an ordering guarantee.
    var children: Set<Self> { get set }

}

/// Path-based lookup and insertion for tree nodes.
extension Tree {

    // MARK: + build

    /// Resolves a path from the roots, inserting missing nodes and returning the final node.
    ///
    /// Components are split using `pathSeparator` without trimming or removing empty names.
    /// A root fetch failure is treated as a missing node, so a new root may be inserted.
    /// Changes remain in the supplied context; this method does not save them.
    static func build(_ moc: NSManagedObjectContext, fromPath path: String) -> Self {
        let fetchRequest = Self.makeFetchRequest()
        fetchRequest.predicate = NSPredicate(format: "parent == nil")
        return path.components(separatedBy: Self.pathSeparator).reduce { result, element in
            (try? (result?.children ?? Set(moc.fetch(fetchRequest))).first { $0.name == element })
                    ?? Self(moc, name: element, parent: result) { nil }
        }
    }

}
