//
//  PercentageAttributeSingleDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: PercentageAttributeSingleDeclaration

/// Defines a persisted single percentage attribute with an optional default integer percentage.
@objc(PercentageAttributeSingleDeclaration)
final class PercentageAttributeSingleDeclaration: BuiltinAttributeDeclaration {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
