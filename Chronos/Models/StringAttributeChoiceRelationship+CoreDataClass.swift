//
//  StringAttributeChoiceRelationship+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: StringAttributeChoiceRelationship

/// Stores a project's selected text value and links it to the corresponding choice definition.
@objc(StringAttributeChoiceRelationship)
final class StringAttributeChoiceRelationship: NSManagedObject, AttributeChoiceValueRelationship {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
