//
//  String+Identifiable.swift
//  Chronos
//

import Foundation


// MARK: String

// MARK: + Identifiable

/// Uses a string's hash as its identity for identifiable collections.
extension String: @retroactive Identifiable {
    /// The integer representation of the string's hash-based identity.
    public typealias ID = Int

    /// The string's hash, which may collide and is not stable across application launches.
    public var id: Int {
        hash
    }

}
