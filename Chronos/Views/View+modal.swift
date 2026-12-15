//
//  View+modal.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: View

extension View {

    // MARK: + modal

    /// Presents a sheet whose edits are confirmed with Done or discarded on dismissal.
    ///
    /// Requires a `ChronosEnvironment` environment object.
    /// `onOpen` runs before editor content appears; `onClose` runs before cleanup on any dismissal.
    @ViewBuilder
    func modal<Content: View, S: StringProtocol>(
            _ title: S? = nil,
            isPresented: Binding<Bool>,
            onOpen: (() -> Void)? = nil,
            onClose: (() -> Void)? = nil,
            @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        self.sheet(isPresented: isPresented) { Modal(title, onOpen: onOpen, onClose: onClose, content: content) }
    }

}
