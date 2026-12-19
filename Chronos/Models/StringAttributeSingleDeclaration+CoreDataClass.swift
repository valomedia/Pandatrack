//
//  StringAttributeSingleDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: StringAttributeSingleDeclaration

/// Defines a named single-text-value attribute for projects, with an optional default value.
@objc(StringAttributeSingleDeclaration)
final class StringAttributeSingleDeclaration: BuiltinAttributeDeclaration {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
