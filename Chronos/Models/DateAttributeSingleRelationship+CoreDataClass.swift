//
//  DateAttributeSingleRelationship+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: DateAttributeSingleRelationship

/// Stores one date attribute for a project and links it to its single-value definition.
@objc(DateAttributeSingleRelationship)
final class DateAttributeSingleRelationship: NSManagedObject, AttributeSingleValueRelationship {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
