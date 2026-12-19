//
//  URLAttributeSingleDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: URLAttributeSingleDeclaration

/// Defines a named single-URL attribute for projects, with an optional default value.
@objc(URLAttributeSingleDeclaration)
final class URLAttributeSingleDeclaration: BuiltinAttributeDeclaration {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
