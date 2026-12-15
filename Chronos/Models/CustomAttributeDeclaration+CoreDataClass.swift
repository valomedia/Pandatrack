//
//  CustomAttributeDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: CustomAttributeDeclaration

/// A named hierarchy node grouping built-in attribute definitions under a dot-separated path.
@objc(CustomAttributeDeclaration)
final class CustomAttributeDeclaration: NSManagedObject, AttributeDeclaration, Node {

    // MARK: - Static properties

    /// Separates attribute namespace components with dots rather than the default node slash.
    public static let pathSeparator: String = "."

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
