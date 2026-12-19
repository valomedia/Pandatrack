//
//  Entry+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: Entry

/// The abstract Core Data base for named time entries associated with projects and tags.
@objc(Entry)
class Entry: NSManagedObject, Item {

    // MARK: - Static properties

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.timeStyle = .none
        return formatter
    }()

    // MARK: - Life cycle methods

    /// Initializes a concrete entry entity, optionally inserting it into a context.
    ///
    /// Passing an abstract entity description terminates with a fatal error.
    override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        guard !entity.isAbstract else { fatalError("init(entity:insertInto:) has not been implemented") }
        super.init(entity: entity, insertInto: context)
    }

    // MARK: - Properties

    /// The interval from the stored start to the current time, recomputed on each access.
    public var interval: DateInterval {
        DateInterval(start: start, end: Date())
    }

    /// The elapsed seconds since the start; assigning it moves the start relative to now.
    public var duration: TimeInterval {
        get { interval.duration }
        set { start = Date() - newValue }
    }

    /// The project's explicit or inherited theme, falling back to `Theme.none`.
    public var theme: Theme {
        project?.resolveTheme() ?? Theme.none
    }

    /// The start date formatted as a localized full date without a time component.
    @objc public var day: String {
        Self.dateFormatter.string(from: start)
    }

}
