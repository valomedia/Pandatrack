//
//  BuiltinAttributeDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: BuiltinAttributeDeclaration

/// The abstract persisted definition shared by built-in single-value, list, and choice attributes.
///
/// Concrete subclasses supply value-specific defaults or choices through the Core Data model.
@objc(BuiltinAttributeDeclaration)
class BuiltinAttributeDeclaration: NSManagedObject, AttributeDeclaration {

    // MARK: - Life cycle methods

    override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        guard !entity.isAbstract else { fatalError("init(entity:insertInto:) has not been implemented") }
        super.init(entity: entity, insertInto: context)
    }

}
