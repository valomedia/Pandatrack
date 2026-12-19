//
//  CurrencyAttributeSingleDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: CurrencyAttributeSingleDeclaration

/// Defines a named single-value monetary attribute for projects, with an optional default value.
@objc(CurrencyAttributeSingleDeclaration)
final class CurrencyAttributeSingleDeclaration: BuiltinAttributeDeclaration {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
