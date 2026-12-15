//
//  CompletedEntry+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: CompletedEntry

/// A persisted time record with explicit start and end dates.
@objc(CompletedEntry)
class CompletedEntry: Entry {

    // MARK: - Static properties

    /// The preferred entry length in seconds, captured from settings on first access.
    static let defaultDuration: TimeInterval = Double(Settings.entryDurationPreference * 60)

    // MARK: - Life cycle methods

    /// Inserts an unsaved record, defaulting its end to now and its start to now minus `defaultDuration`.
    ///
    /// The default start is relative to now even when a custom end is supplied.
    /// A nil name becomes empty, and only non-nil project and tag arguments are assigned.
    convenience init(
            _ context: NSManagedObjectContext,
            name: String? = nil,
            start: Date? = nil,
            end: Date? = nil,
            project: Project? = nil,
            tags: Set<Tag>? = nil
    ) {
        self.init(entity: Self.entity(in: context)!, insertInto: context)
        primitiveName = name ?? ""
        primitiveStart = start ?? Date() - CompletedEntry.defaultDuration
        primitiveEnd = end ?? Date()

        if let project = project { self.project = project }
        if let tags = tags { self.tags = tags }
    }

    /// Inserts an unsaved record using the interval's exact start and end dates.
    convenience init(
            _ context: NSManagedObjectContext,
            name: String? = nil,
            interval: DateInterval,
            project: Project? = nil,
            tags: Set<Tag>? = nil
    ) {
        self.init(context, name: name, start: interval.start, end: interval.end, project: project, tags: tags)
    }

    /// Inserts a completed snapshot ending now, copying the running entry's name, start, project, and tags.
    ///
    /// The running entry is neither deleted nor stopped by this initializer.
    convenience init(_ context: NSManagedObjectContext, from entry: RunningEntry) {
        self.init(context, name: entry.name, start: entry.start, project: entry.project, tags: entry.tags)
    }

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

    // MARK: - Properties

    /// The stored start-to-end interval; assigning it replaces both endpoints.
    public override var interval: DateInterval {
        get {
            DateInterval(start: start, end: end)
        }
        set {
            start = newValue.start
            end = newValue.end
        }
    }

    /// The recorded length in seconds; assigning it moves `end` while preserving `start`.
    public override var duration: TimeInterval {
        get { interval.duration }
        set { interval.duration = newValue }
    }

}
