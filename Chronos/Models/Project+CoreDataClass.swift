//
//  Project+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData
import OrderedCollections


// MARK: Project

/// A hierarchical container for time entries and attribute values with optional theme inheritance.
@objc(Project)
final class Project: NSManagedObject, Tree {

    // MARK: - Life cycle methods

    /// Inserts a project with optional theme, completed entries, parent, and builder-supplied children.
    ///
    /// A missing name becomes empty; a `nil` theme allows inheritance from an ancestor.
    /// The children builder is evaluated once, and the context is not saved.
    convenience init(
            _ moc: NSManagedObjectContext,
            name: String? = nil,
            theme: Theme? = nil,
            entries: Set<CompletedEntry>? = nil,
            parent: Project? = nil,
            @SetBuilder<Project> _ children: () -> Set<Project>? = { nil }) {
        self.init(entity: Self.entity(in: moc)!, insertInto: moc)
        primitiveName = name ?? ""
        primitiveTheme = theme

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

    /// Inserts a named tree node with optional parent and children, without an explicit theme or entries.
    convenience init(
            _ moc: NSManagedObjectContext,
            name: String,
            parent: Project? = nil,
            @SetBuilder<Project> _ children: () -> Set<Project>? = { nil }) {
        self.init(moc, name: name, theme: nil, entries: nil, parent: parent, children)
    }

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

    // MARK: - Methods

    /// Returns this project's theme or the nearest ancestor's theme, or `nil` if none is set.
    ///
    /// An explicit `Theme.none` stops inheritance just like any other theme.
    /// The parent chain must be acyclic.
    func resolveTheme() -> Theme? {
        theme ?? parent?.resolveTheme()
    }

}
