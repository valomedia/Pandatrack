//
//  Entity.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: Entity

/// Common Core Data lookup and insertion-timestamp APIs supplied by generated model extensions.
protocol Entity: Hashable {
    /// The managed result type returned by this entity's fetch requests.
    associatedtype FetchRequestResultType: NSFetchRequestResult

    // MARK: - Static properties

    /// The entity name used to look up the type in the Core Data model.
    static var entityName: String { get }

    // MARK: - Class methods

    /// Looks up the entity description in the context's model, returning nil if it is absent.
    static func entity(in managedObjectContext: NSManagedObjectContext) -> NSEntityDescription?

    /// Creates an unfiltered request for this entity without executing it.
    static func makeFetchRequest() -> NSFetchRequest<FetchRequestResultType>

    // MARK: - Properties

    /// The underlying insertion timestamp, accessed without Core Data change notifications.
    var primitiveTimestamp: Date? { get set }

    /// The insertion timestamp with Core Data access and change notifications.
    ///
    /// Generated accessors return the current date if the primitive value is absent.
    var timestamp: Date { get set }

}
