//
//  KeyboardReadable.swift
//  Chronos
//

import Foundation
import Combine
import UIKit


// MARK: KeyboardReadable

/// Provides a publisher of keyboard visibility changes for views that react to keyboard presentation.
protocol KeyboardReadable {

    // MARK: - Properties

    /// Emits `true` when the keyboard will show and `false` when it will hide.
    var keyboardPublisher: AnyPublisher<Bool, Never> { get }

}

// MARK: + keyboardPublisher

extension KeyboardReadable {

    /// Merges keyboard show/hide notifications without emitting an initial visibility value.
    var keyboardPublisher: AnyPublisher<Bool, Never> {
        Publishers
                .Merge(
                        NotificationCenter
                                .default
                                .publisher(for: UIResponder.keyboardWillShowNotification)
                                .map { _ in true },
                        NotificationCenter
                                .default
                                .publisher(for: UIResponder.keyboardWillHideNotification)
                                .map { _ in false }
                )
                .eraseToAnyPublisher()
    }

}
