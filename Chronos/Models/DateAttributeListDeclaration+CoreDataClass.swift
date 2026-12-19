//
//  DateAttributeListDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: DateAttributeListDeclaration

/// Defines a named date-list attribute for projects, with an optional default list.
@objc(DateAttributeListDeclaration)
final class DateAttributeListDeclaration: BuiltinAttributeDeclaration {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
