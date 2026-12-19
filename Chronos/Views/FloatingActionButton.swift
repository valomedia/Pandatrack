//
//  FloatingActionButton.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: FloatingActionButton

/// Displays a circular accent-colored action button with an accessible "Add" label.
struct FloatingActionButton: View {

    // MARK: - Life cycle methods

    /// Creates a floating action button with optional icon and action overrides.
    ///
    /// - Parameters:
    ///   - image: The button icon; defaults to the system plus symbol.
    ///   - accessibilityIdentifier: An optional identifier for accessibility-based automation.
    ///   - action: Runs on activation; `nil` leaves the button with a no-op action.
    init(image: Image? = nil, accessibilityIdentifier: String? = nil, action: (()->())? = nil) {
        self.image = image ?? Image(systemName: "plus")
        self.accessibilityIdentifier = accessibilityIdentifier
        self.action = action ?? {}
    }

    // MARK: - Properties

    /// The icon displayed inside the circular button.
    let image: Image

    var body: some View {
        Button(action: action) {
            image
                    .imageScale(.large)
                    .padding()
        }
                .buttonStyle(.plain)
                .if(colorScheme == .light) { $0.colorInvert() }
                .background(Circle().fill(Color.accentColor))
                .accessibilityLabel("Add")
                .ifNotNil(accessibilityIdentifier) { $0.accessibilityIdentifier($1) }
                .padding()
    }

    @Environment(\.colorScheme)
    private var colorScheme: ColorScheme

    private let accessibilityIdentifier: String?

    // MARK: - Methods

    /// Runs when the button is activated.
    let action: ()->()

}


// MARK: FloatingActionButton_Previews

class FloatingActionButton_Previews: PreviewProvider {

    // MARK: - Static properties

    static var previews: some View {
        FloatingActionButton()
                .previewLayout(.sizeThatFits)
    }

}
