//
//  View+floatingActionButton.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: View

extension View {

    /// Overlays a circular action button at the view's bottom trailing corner.
    ///
    /// Defaults to a plus icon and a no-op action, with the accessibility label “Add”.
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
