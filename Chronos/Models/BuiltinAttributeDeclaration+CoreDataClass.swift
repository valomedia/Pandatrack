//
//  BuiltinAttributeDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: BuiltinAttributeDeclaration

/// The abstract Core Data base for named built-in attribute definitions within custom groups.
@objc(BuiltinAttributeDeclaration)
class BuiltinAttributeDeclaration: NSManagedObject, AttributeDeclaration {

    // MARK: - Life cycle methods

    /// Initializes a concrete attribute declaration, optionally inserting it into a context.
    ///
    /// Passing an abstract entity description terminates with a fatal error.
    override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        guard !entity.isAbstract else { fatalError("init(entity:insertInto:) has not been implemented") }
        super.init(entity: entity, insertInto: context)
    }

}
