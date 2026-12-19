//
//  Tag+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: Tag

/// A hierarchical label for grouping time entries under slash-separated paths.
@objc(Tag)
final class Tag: NSManagedObject, Tree {

    // MARK: - Life cycle methods

    /// Inserts a tag with optional completed entries, parent, and builder-supplied children.
    ///
    /// A missing name becomes empty.
    /// The children builder is evaluated once, and the context is not saved.
    convenience init(
            _ moc: NSManagedObjectContext,
            name: String? = nil,
            entries: Set<CompletedEntry>? = nil,
            parent: Tag? = nil,
            @SetBuilder<Tag> _ children: () -> Set<Tag>? = { nil }) {
        self.init(entity: Self.entity(in: moc)!, insertInto: moc)
        primitiveName = name ?? ""

        if let entries = entries {
            self.entries = entries
        }

        if let parent = parent {
            self.parent = parent
        }

        if let children = children() {
            self.children = children
        }
    }

    /// Inserts a named tree node with optional parent and children and no explicit entry assignments.
    convenience init(
            _ moc: NSManagedObjectContext,
            name: String,
            parent: Tag? = nil,
            @SetBuilder<Tag> _ children: () -> Set<Tag>? = { nil }) {
        self.init(moc, name: name, entries: nil, parent: parent, children)
    }

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
