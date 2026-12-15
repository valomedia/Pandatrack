//
//  KeyboardReadable.swift
//  Chronos
//

import Foundation
import Combine
import UIKit


// MARK: KeyboardReadable

/// Provides a stream of keyboard visibility changes for views that react to text input.
protocol KeyboardReadable {

    // MARK: - Properties

    /// Emits true when the keyboard will appear and false when it will disappear.
    ///
    /// The default implementation observes notifications and does not emit an initial state.
    var keyboardPublisher: AnyPublisher<Bool, Never> { get }

}

// MARK: + keyboardPublisher

extension KeyboardReadable {

    /// Merges keyboard will-show and will-hide notifications without replaying visibility state.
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
