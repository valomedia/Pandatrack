//
//  CurrencyAttributeChoiceRelationship+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: CurrencyAttributeChoiceRelationship

/// Stores a project's selected monetary value and links it to the corresponding choice definition.
@objc(CurrencyAttributeChoiceRelationship)
final class CurrencyAttributeChoiceRelationship: NSManagedObject, AttributeChoiceValueRelationship {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
