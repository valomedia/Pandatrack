//
//  RunningEntry+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: RunningEntry

/// An in-progress time entry whose interval extends from its start to the current time.
@objc(RunningEntry)
class RunningEntry: Entry {

    // MARK: - Life cycle methods

    /// Inserts a running entry with optional name, start, project, and tags without saving.
    ///
    /// A missing name becomes empty and a missing start uses the current time.
    convenience init(
            _ context: NSManagedObjectContext,
            name: String? = nil,
            start: Date? = nil,
            project: Project? = nil,
            tags: Set<Tag>? = nil
    ) {
        self.init(entity: Self.entity(in: context)!, insertInto: context)
        primitiveName = name ?? ""
        primitiveStart = start ?? Date()

        if let project = project { self.project = project }
        if let tags = tags { self.tags = tags }
    }

    /// Starts a new running entry now, reusing a completed entry's name, project, and tags.
    ///
    /// The completed entry remains unchanged; its end is not used as the new start.
    convenience init(_ context: NSManagedObjectContext, continueFrom entry: CompletedEntry) {
        self.init(context, name: entry.name, start: Date(), project: entry.project, tags: entry.tags)
    }

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
