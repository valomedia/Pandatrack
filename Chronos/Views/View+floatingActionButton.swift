//
//  View+floatingActionButton.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: View

extension View {

    /// Overlays a floating action button at the view's bottom-trailing corner.
    ///
    /// - Parameters:
    ///   - image: The icon to show; defaults to the system plus symbol.
    ///   - accessibilityIdentifier: An optional identifier applied to the button.
    ///   - action: Runs on activation; `nil` uses a no-op action.
    func floatingActionButton(
            image: Image? = nil,
            accessibilityIdentifier: String? = nil,
            action: (()->())? = nil) -> some View {
        ZStack {
            self
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    FloatingActionButton(
                            image: image,
                            accessibilityIdentifier: accessibilityIdentifier,
                            action: action)
                }
            }
        }
    }

}
