//
//  Binding+map.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Binding

extension Binding {

    // MARK: + map

    /// Projects this binding into another value while writing changes back to the source.
    ///
    /// - Parameters:
    ///   - get: Reads the projected value from the current source value.
    ///   - set: Updates the source in place when the projected binding is written.
    /// - Returns: A binding backed by this binding rather than an independent copy.
    func map<Subject>(
		get: @escaping (Value) -> Subject,
		set: @escaping (inout Value, Subject) -> Void
	) -> Binding<Subject> {
		.init(
			get: { get(wrappedValue) },
			set: { set(&wrappedValue, $0) }
		)
	}

}
