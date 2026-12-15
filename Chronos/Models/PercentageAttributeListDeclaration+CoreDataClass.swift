//
//  PercentageAttributeListDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: PercentageAttributeListDeclaration

/// Defines a persisted percentage-list attribute with an optional default list of integer percentages.
@objc(PercentageAttributeListDeclaration)
final class PercentageAttributeListDeclaration: BuiltinAttributeDeclaration {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
