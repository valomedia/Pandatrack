//
//  Binding+map.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Binding

extension Binding {

    // MARK: + map

    /// Projects a binding through a read transform and an in-place write transform.
    ///
    /// Writes receive the current source value and the new projected value,
    /// allowing unrelated source fields to remain unchanged.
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
