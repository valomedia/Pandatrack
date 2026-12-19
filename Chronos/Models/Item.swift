//
//  Item.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: Item

/// A named model object whose name is accessible through Objective-C.
@objc protocol Item {

    // MARK: - Properties

    /// The editable name used to identify the item to the user.
    var name: String { get set }

}
