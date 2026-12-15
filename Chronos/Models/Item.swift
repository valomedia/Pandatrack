//
//  Item.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: Item

/// A model object with an editable display name accessible through Objective-C.
@objc protocol Item {

    // MARK: - Properties

    /// The item's display name, also used as a path component by hierarchical models.
    var name: String { get set }

}
