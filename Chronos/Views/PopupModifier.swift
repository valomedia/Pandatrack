//
//  Popup.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Popup

/// Attaches popup presentation to a view through a backing popup controller.
struct PopupModifier<Popup: View>: ViewModifier {

    // MARK: - Life cycle methods

    /// Creates a popup attachment controlled by a presentation binding and content builder.
    init(isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> Popup) {
        _isPresented = isPresented
        popup = content
    }

    // MARK: - Properties

    /// Controls popup visibility and receives presentation-state changes from the controller.
    @Binding var isPresented: Bool

    // MARK: - Methods

    /// Builds the content presented by the popup controller.
    let popup: () -> Popup

    func body(content: Content) -> some View {
        content.background(PopupController(isPresented: $isPresented, popup: popup))
    }

}
