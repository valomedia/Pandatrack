//
//  View+modal.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: View

extension View {

    // MARK: + modal

    /// Presents an editing sheet with Cancel/Done controls and confirmation-based changes.
    ///
    /// - Parameters:
    ///   - title: The sheet's navigation title; absent or empty values display "Untitled".
    ///   - isPresented: Controls the sheet's presentation state.
    ///   - onOpen: Runs after change tracking begins and before editor content appears.
    ///   - onClose: Runs on disappearance before unconfirmed changes are discarded.
    ///   - content: Builds the editing content inside the sheet.
    ///
    /// The view hierarchy must provide the `ChronosEnvironment` used by `Modal`.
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
