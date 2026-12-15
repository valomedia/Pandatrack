//
//  CurrencyAttributeListDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: CurrencyAttributeListDeclaration

/// Defines a persisted monetary-list attribute with an optional default list of amounts and codes.
@objc(CurrencyAttributeListDeclaration)
final class CurrencyAttributeListDeclaration: BuiltinAttributeDeclaration {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
