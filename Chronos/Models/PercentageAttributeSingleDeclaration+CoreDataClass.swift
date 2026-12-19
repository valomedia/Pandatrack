//
//  PercentageAttributeSingleDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: PercentageAttributeSingleDeclaration

/// Defines a named single-percentage attribute for projects, with an optional default value.
@objc(PercentageAttributeSingleDeclaration)
final class PercentageAttributeSingleDeclaration: BuiltinAttributeDeclaration {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
