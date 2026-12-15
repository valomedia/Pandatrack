//
//  View+popup.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: View

// MARK: + popup

extension View {

    /// Presents controller-hosted popup content anchored to this view.
    ///
    /// The presentation binding is also updated when the controller dismisses the popup.
    func popup<Content: View>(isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> Content) -> some View {
        self.modifier(PopupModifier(isPresented: isPresented, content: content))
    }

}
