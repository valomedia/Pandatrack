//
//  Binding+subscript.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Binding

extension Binding {

    // MARK: + subscript

    /// Projects a required property of an optional value as an optional binding.
    ///
    /// Writing nil clears the entire source value.
    /// A nonnil write is ignored when the source is nil; it does not create a source value.
    subscript<WrappedValue, WrappedSubject>(_ keyPath: WritableKeyPath<WrappedValue, WrappedSubject>)
			-> Binding<WrappedSubject?> where Value == WrappedValue? {
		.init(
				get: {
					wrappedValue?[keyPath: keyPath]
				},
				set: { newValue in
					if let newValue = newValue {
						wrappedValue?[keyPath: keyPath] = newValue
					} else {
						wrappedValue = nil
					}
				}
		)
    }

	/// Projects an optional property of an optional value as a flattened optional binding.
	///
	/// Writing nil clears the entire source, not just the projected property.
	/// A nonnil write is ignored when the source is nil.
	subscript<WrappedValue, WrappedSubject>(_ keyPath: WritableKeyPath<WrappedValue, WrappedSubject?>)
			-> Binding<WrappedSubject?> where Value == WrappedValue? {
		.init(
				get: {
					wrappedValue?[keyPath: keyPath]
				},
				set: { newValue in
					if let newValue = newValue {
						wrappedValue?[keyPath: keyPath] = newValue
					} else {
						wrappedValue = nil
					}
				}
		)
	}

}
