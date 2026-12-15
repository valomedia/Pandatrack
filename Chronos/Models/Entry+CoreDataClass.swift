//
//  Entry+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: Entry

/// The abstract persisted base for time records, with shared naming, grouping, and timing APIs.
///
/// Instantiate a running or completed entry rather than the abstract Core Data entity.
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

    override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        guard !entity.isAbstract else { fatalError("init(entity:insertInto:) has not been implemented") }
        super.init(entity: entity, insertInto: context)
    }

    // MARK: - Properties

    /// The elapsed interval from `start` to the current instant, recomputed on each access.
    ///
    /// Completed entries override this to use their stored end date.
    public var interval: DateInterval {
        DateInterval(start: start, end: Date())
    }

    /// The interval length in seconds; assigning it moves `start` relative to the current instant.
    ///
    /// Completed entries override the setter to adjust the stored end date instead.
    public var duration: TimeInterval {
        get { interval.duration }
        set { start = Date() - newValue }
    }

    /// The project's nearest explicit theme, falling back to the default palette.
    public var theme: Theme {
        project?.resolveTheme() ?? Theme.none
    }

    /// The localized full-date label for `start`, suitable for grouping entries by display day.
    @objc public var day: String {
        Self.dateFormatter.string(from: start)
    }

}
