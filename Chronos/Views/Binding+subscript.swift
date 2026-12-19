//
//  Binding+subscript.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Binding

extension Binding {

    // MARK: + subscript

    /// Projects a required property of an optional value into an optional binding.
    ///
    /// Writing `nil` clears the entire source value.
    /// Writing a non-`nil` value changes the property only if the source already exists.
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

	/// Projects an optional property of an optional value into a binding.
	///
	/// Writing `nil` clears the entire source value, not just the property.
	/// Writing a non-`nil` value changes the property only if the source already exists.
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
