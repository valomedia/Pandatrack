//
//  String+Identifiable.swift
//  Chronos
//

import Foundation


// MARK: String

// MARK: + Identifiable

extension String: @retroactive Identifiable {
    /// The integer hash type used as a string's identity.
    ///
    public typealias ID = Int

    /// This string's hash, which may collide and is not stable across process launches.
    ///
    public var id: Int {
        hash
    }

}
