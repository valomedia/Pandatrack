//
//  StringAttributeChoiceDeclaration+CoreDataClass.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: StringAttributeChoiceDeclaration

/// Defines a persisted project attribute with a predefined list of text choices.
@objc(StringAttributeChoiceDeclaration)
final class StringAttributeChoiceDeclaration: BuiltinAttributeDeclaration {

    // MARK: - Life cycle methods

    private override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

}
