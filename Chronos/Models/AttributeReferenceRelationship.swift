//
//  AttributeReferenceRelationship.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: AttributeReferenceRelationship

/// Marks an attribute link represented by a reference rather than an embedded value.
///
/// This marker adds no requirements for resolving the referenced object.
protocol AttributeReferenceRelationship: AttributeRelationship {}
