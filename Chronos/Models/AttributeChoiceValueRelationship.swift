//
//  AttributeChoiceValueRelationship.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: AttributeChoiceValueRelationship

/// Marks a stored selection from an attribute declaration's available choices.
///
/// Conformance alone does not validate membership in the choices.
protocol AttributeChoiceValueRelationship: AttributeValueRelationship {}
