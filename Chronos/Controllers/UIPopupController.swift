//
//  UIPopupController.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: UIPopupController

/// Presents SwiftUI content in a UIKit popover without adapting it to a full-screen presentation.
///
class UIPopupController<Popup: View>: UIViewController, UIPopoverPresentationControllerDelegate {

    // MARK: - Life cycle methods

    /// Creates a popover presenter with a callback for delegate-reported dismissal.
    ///
    /// Calling `dismissPopup()` directly does not invoke the callback.
    ///
    init(onDismiss: @escaping () -> ()) {
        self.onDismiss = onDismiss
        super.init(nibName: nil, bundle:nil)
    }

    /// Unavailable because this controller must be created with a dismissal callback.
    ///
    @available(*, unavailable)
    @MainActor
    @objc
    required dynamic init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Properties

    /// The hosted popover content, or `nil` before presentation and after dismissal begins.
    ///
    var hostingController: UIHostingController<Popup>?

    // MARK: - Methods

    /// Called when the presentation delegate reports that the popover will be dismissed.
    ///
    let onDismiss: () -> Void

    /// Presents new popover content or replaces the content of the existing hosting controller.
    ///
    /// Anchors a new popover to this controller's view bounds
    /// and sizes the hosting controller to fit the supplied content.
    ///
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

    /// Dismisses the hosted popover with animation and clears the stored hosting controller.
    ///
    /// Does nothing if there is no popover, and avoids dismissing one already being dismissed.
    /// Does not call `onDismiss` directly.
    ///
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
