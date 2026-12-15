//
//  StringAttributeSingleDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: StringAttributeSingleDeclaration

/// Defines a persisted single text attribute with an optional default string.
@objc(StringAttributeSingleDeclaration)
final class StringAttributeSingleDeclaration: BuiltinAttributeDeclaration {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
