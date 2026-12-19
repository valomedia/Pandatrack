//
//  Entity.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: Entity

/// A timestamped Core Data entity with metadata lookup and typed fetch requests.
protocol Entity: Hashable {
    /// The result type returned when fetching this entity.
    associatedtype FetchRequestResultType: NSFetchRequestResult

    // MARK: - Static properties

    /// The entity's name in the Core Data model.
    static var entityName: String { get }

    // MARK: - Class methods

    /// Looks up this entity's description in the context's model, or returns `nil` if absent.
    static func entity(in managedObjectContext: NSManagedObjectContext) -> NSEntityDescription?

    /// Creates a fetch request targeting this entity's result type.
    static func makeFetchRequest() -> NSFetchRequest<FetchRequestResultType>

    // MARK: - Properties

    /// The optional timestamp backing value accessed through Core Data's primitive storage.
    var primitiveTimestamp: Date? { get set }

    /// The nonoptional timestamp exposed by the entity's managed accessor.
    var timestamp: Date { get set }

}
