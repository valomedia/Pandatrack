//
//  ErrorWrapper.swift
//  Chronos
//

import Foundation


// MARK: ErrorWrapper

/// Pairs an error with recovery guidance and an identity for SwiftUI presentation.
struct ErrorWrapper: Identifiable {

    // MARK: - Properties

    /// A fresh presentation identity, independent of the underlying error's contents.
    let id: UUID = UUID()

    /// The underlying failure whose localized description can be shown to the user.
    let error: Error

    /// User-facing advice on how to recover from the failure.
    let guidance: String

}
