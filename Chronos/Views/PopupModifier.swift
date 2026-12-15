//
//  Popup.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Popup

/// Anchors a controller-backed popup to the modified view's background.
struct PopupModifier<Popup: View>: ViewModifier {

    // MARK: - Life cycle methods

    /// Creates a popup with externally controlled presentation and a content builder.
    init(isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> Popup) {
        _isPresented = isPresented
        popup = content
    }

    // MARK: - Properties

    /// Controls presentation and is updated when the popup controller dismisses.
    @Binding var isPresented: Bool

    // MARK: - Methods

    /// Builds the content hosted by the popup controller.
    let popup: () -> Popup

    func body(content: Content) -> some View {
        content.background(PopupController(isPresented: $isPresented, popup: popup))
    }

}
