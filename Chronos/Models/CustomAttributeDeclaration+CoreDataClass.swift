//
//  CustomAttributeDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: CustomAttributeDeclaration

/// A hierarchical group of built-in attribute definitions with dot-separated paths.
@objc(CustomAttributeDeclaration)
final class CustomAttributeDeclaration: NSManagedObject, AttributeDeclaration, Node {

    // MARK: - Static properties

    /// Separates custom attribute group names with a dot rather than the default slash.
    public static let pathSeparator: String = "."

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
