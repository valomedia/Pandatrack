//
//  Tag+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: Tag

/// A hierarchical label that groups time entries independently of their projects.
@objc(Tag)
final class Tag: NSManagedObject, Tree {

    // MARK: - Life cycle methods

    /// Inserts an unsaved tag, optionally associating entries and parent or child tags.
    ///
    /// A nil name becomes empty, and the children builder is evaluated once.
    /// Nil relationship arguments leave the new object's initial relationships unchanged.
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

    /// Inserts a named tree node without assigning entries.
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
