//
//  View+popup.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: View

// MARK: + popup

extension View {

    /// Attaches a popup whose visibility is controlled by the supplied binding.
    ///
    /// - Parameters:
    ///   - isPresented: Controls presentation and receives visibility changes from the popup.
    ///   - content: Builds the view to present in the popup.
    func popup<Content: View>(isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> Content) -> some View {
        self.modifier(PopupModifier(isPresented: isPresented, content: content))
    }

}
