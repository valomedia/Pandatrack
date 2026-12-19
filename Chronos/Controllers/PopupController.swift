//
//  PopupModifierController.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: PopupModifierController

/// Bridges a SwiftUI presentation binding to a UIKit popover containing SwiftUI content.
struct PopupController<Popup: View>: UIViewControllerRepresentable {

    // MARK: - Life cycle methods

    /// Creates a popover bridge controlled by the supplied presentation binding.
    ///
    /// - Parameters:
    ///   - isPresented: Whether to show the popover; set to `false` when the user dismisses it.
    ///   - popup: Builds the content when the popover is presented or updated.
    init(isPresented: Binding<Bool>, @ViewBuilder popup: @escaping () -> Popup) {
        self._isPresented = isPresented
        self.popup = popup
    }

    // MARK: - Properties

    /// Whether the UIKit popover should be presented.
    @Binding var isPresented: Bool

    // MARK: - Methods

    /// Builds the current SwiftUI content for the popover.
    let popup: () -> Popup

    func makeUIViewController(context: UIViewControllerRepresentableContext<PopupController<Popup>>)
            -> UIPopupController<Popup> {
        UIPopupController {
            isPresented = false
        }
    }

    func updateUIViewController(
            _ uiViewController: UIPopupController<Popup>,
            context: UIViewControllerRepresentableContext<PopupController<Popup>>) {
        isPresented ? uiViewController.presentPopup(popup: popup) : uiViewController.dismissPopup()
    }

}
