//
//  RunningEntry+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: RunningEntry

/// A persisted timer record whose elapsed interval ends at the current instant.
@objc(RunningEntry)
class RunningEntry: Entry {

    // MARK: - Life cycle methods

    /// Inserts an unsaved timer record, defaulting its name to empty and its start to now.
    ///
    /// Only non-nil project and tag arguments are assigned; this does not schedule timer updates.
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

    /// Starts a new unsaved record now with the completed entry's name, project, and tags.
    ///
    /// The completed record remains unchanged, and its original start is not reused.
    convenience init(_ context: NSManagedObjectContext, continueFrom entry: CompletedEntry) {
        self.init(context, name: entry.name, start: Date(), project: entry.project, tags: entry.tags)
    }

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
