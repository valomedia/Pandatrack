//
//  CompletedEntry+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: CompletedEntry

/// A persisted time entry with an explicit start and end.
@objc(CompletedEntry)
class CompletedEntry: Entry {

    // MARK: - Static properties

    /// The preferred entry length in seconds, captured when this static value is initialized.
    static let defaultDuration: TimeInterval = Double(Settings.entryDurationPreference * 60)

    // MARK: - Life cycle methods

    /// Inserts a completed entry with optional name, bounds, project, and tags without saving.
    ///
    /// A missing name becomes empty; a missing start is now minus `defaultDuration`,
    /// and a missing end is now.
    /// Start and end defaults are chosen independently of any supplied bound.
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

    /// Inserts a completed entry using the interval's bounds and optional descriptive metadata.
    convenience init(
            _ context: NSManagedObjectContext,
            name: String? = nil,
            interval: DateInterval,
            project: Project? = nil,
            tags: Set<Tag>? = nil
    ) {
        self.init(context, name: name, start: interval.start, end: interval.end, project: project, tags: tags)
    }

    /// Inserts a completed copy of a running entry, ending now and retaining its metadata.
    ///
    /// The running entry is neither deleted nor otherwise modified.
    convenience init(_ context: NSManagedObjectContext, from entry: RunningEntry) {
        self.init(context, name: entry.name, start: entry.start, project: entry.project, tags: entry.tags)
    }

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

    // MARK: - Properties

    /// The interval between stored bounds; assigning it replaces both start and end.
    public override var interval: DateInterval {
        get {
            DateInterval(start: start, end: end)
        }
        set {
            start = newValue.start
            end = newValue.end
        }
    }

    /// The stored interval's length in seconds; assigning it moves the end while keeping the start.
    public override var duration: TimeInterval {
        get { interval.duration }
        set { interval.duration = newValue }
    }

}
