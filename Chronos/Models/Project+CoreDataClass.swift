//
//  Project+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData
import OrderedCollections


// MARK: Project

/// A hierarchical container for time entries and custom attribute values, with an inheritable theme.
@objc(Project)
final class Project: NSManagedObject, Tree {

    // MARK: - Life cycle methods

    /// Inserts an unsaved project with optional entries, hierarchy links, and an explicit theme.
    ///
    /// A nil name becomes empty; a nil theme allows inheritance from ancestors.
    /// The children builder is evaluated once, and nil leaves the initial relationship unchanged.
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

    /// Inserts a named tree node without entries or an explicit theme.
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

    /// Returns the nearest explicit theme on this project or its ancestors, or nil if none exists.
    ///
    /// An explicit `Theme.none` stops inheritance just like any other theme.
    func resolveTheme() -> Theme? {
        theme ?? parent?.resolveTheme()
    }

}
