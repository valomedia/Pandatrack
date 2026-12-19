//
//  UIPopupController.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: UIPopupController

/// Presents SwiftUI content in a popover anchored to this controller's view.
class UIPopupController<Popup: View>: UIViewController, UIPopoverPresentationControllerDelegate {

    // MARK: - Life cycle methods

    /// Creates a popover presenter with a callback for user-driven dismissal.
    ///
    /// - Parameter onDismiss: Called when the presentation controller reports an impending dismissal.
    init(onDismiss: @escaping () -> ()) {
        self.onDismiss = onDismiss
        super.init(nibName: nil, bundle:nil)
    }

    @available(*, unavailable)
    @MainActor
    @objc
    required dynamic init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Properties

    /// The hosting controller retained while the popup is presented, or `nil` when cleared.
    var hostingController: UIHostingController<Popup>?

    // MARK: - Methods

    /// Notifies the caller when the user dismisses the popup through its presentation controller.
    let onDismiss: () -> Void

    /// Presents a new popover or replaces the content of the currently hosted popup.
    ///
    /// Updates the preferred size to fit the content after either operation.
    /// - Parameter popup: Builds the SwiftUI content to host.
    func presentPopup(popup: () -> Popup) {
        let hostingController: UIHostingController<Popup>
        if self.hostingController != nil {
            hostingController = self.hostingController!
            hostingController.rootView = popup()
        } else {
            hostingController = UIHostingController(rootView: popup())
            self.hostingController = hostingController
            hostingController.modalPresentationStyle = .popover
            hostingController.popoverPresentationController?.sourceView = view
            hostingController.popoverPresentationController?.sourceRect = view.bounds
            hostingController.popoverPresentationController?.delegate = self
            present(hostingController, animated: true)
        }
        hostingController.preferredContentSize = hostingController.sizeThatFits(in: UIView.layoutFittingExpandedSize)
    }

    /// Dismisses the hosted popup if needed and clears it without calling `onDismiss`.
    func dismissPopup() {
        defer { hostingController = nil }
        guard let hostingController, !hostingController.isBeingDismissed else { return }
        hostingController.dismiss(animated: true)
    }

    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        .none
    }

    func presentationControllerWillDismiss(_ presentationController: UIPresentationController) {
        hostingController = nil
        onDismiss()
    }

}
