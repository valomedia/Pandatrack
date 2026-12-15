//
//  URLAttributeChoiceRelationship+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: URLAttributeChoiceRelationship

/// Stores a project's selected URL and links it to the corresponding choice definition.
@objc(URLAttributeChoiceRelationship)
final class URLAttributeChoiceRelationship: NSManagedObject, AttributeChoiceValueRelationship {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
