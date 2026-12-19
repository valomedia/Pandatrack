//
//  URLAttributeListDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: URLAttributeListDeclaration

/// Defines a named URL-list attribute for projects, with an optional default list.
@objc(URLAttributeListDeclaration)
final class URLAttributeListDeclaration: BuiltinAttributeDeclaration {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
