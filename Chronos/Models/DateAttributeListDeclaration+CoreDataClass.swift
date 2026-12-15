//
//  DateAttributeListDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: DateAttributeListDeclaration

/// Defines a persisted date-list attribute with an optional default list of date values.
@objc(DateAttributeListDeclaration)
final class DateAttributeListDeclaration: BuiltinAttributeDeclaration {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
