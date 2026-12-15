//
//  URLAttributeSingleDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: URLAttributeSingleDeclaration

/// Defines a persisted single URL attribute with an optional default URL.
@objc(URLAttributeSingleDeclaration)
final class URLAttributeSingleDeclaration: BuiltinAttributeDeclaration {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
