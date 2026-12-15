//
//  PopupModifierController.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: PopupModifierController

/// Bridges a SwiftUI presentation binding to a UIKit popover containing SwiftUI content.
///
struct PopupController<Popup: View>: UIViewControllerRepresentable {

    // MARK: - Life cycle methods

    /// Creates a popover bridge with lazily built content and two-way presentation state.
    ///
    /// Interactive dismissal sets `isPresented` to `false`.
    ///
    init(isPresented: Binding<Bool>, @ViewBuilder popup: @escaping () -> Popup) {
        self._isPresented = isPresented
        self.popup = popup
    }

    // MARK: - Properties

    /// Whether the popover should be visible; interactive dismissal clears this binding.
    ///
    @Binding var isPresented: Bool

    // MARK: - Methods

    /// Builds the popover content whenever a presented controller is updated.
    ///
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
