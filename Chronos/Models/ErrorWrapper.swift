//
//  ErrorWrapper.swift
//  Chronos
//

import Foundation


// MARK: ErrorWrapper

/// An identifiable error presentation paired with guidance for the user.
struct ErrorWrapper: Identifiable {

    // MARK: - Properties

    /// A fresh identity for this presentation, independent of the underlying error.
    let id: UUID = UUID()

    /// The underlying failure to present.
    let error: Error

    /// User-facing advice about recovering from the failure.
    let guidance: String

}
