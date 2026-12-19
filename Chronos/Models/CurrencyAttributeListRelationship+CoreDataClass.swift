//
//  CurrencyAttributeListRelationship+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: CurrencyAttributeListRelationship

/// Stores a project's list of monetary values and links it to its attribute declaration.
@objc(CurrencyAttributeListRelationship)
final class CurrencyAttributeListRelationship: NSManagedObject, AttributeListValueRelationship {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
