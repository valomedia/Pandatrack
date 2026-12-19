//
//  DeleteButton.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: DeleteButton

/// Presents a destructive action only after the user confirms it in a dialog.
struct DeleteButton: View {

    // MARK: - Life cycle methods

    /// Creates a deletion control with localized button and confirmation text.
    ///
    /// - Parameters:
    ///   - buttonText: The label for both the initial button and the destructive confirmation.
    ///   - confirmationQuestion: The visible title of the confirmation dialog.
    ///   - supplementalMessage: Optional detail shown below the confirmation title.
    ///   - action: Runs only when the destructive confirmation is selected.
    init(
            buttonText: LocalizedStringKey,
            confirmationQuestion: LocalizedStringKey,
            supplementalMessage: LocalizedStringKey? = nil,
            action: @escaping () -> Void) {
        self.buttonText = buttonText
        self.confirmationQuestion = confirmationQuestion
        self.supplementalMessage = supplementalMessage
        self.action = action
    }

    // MARK: - Properties

    /// The localized label shared by the initial and confirmation buttons.
    let buttonText: LocalizedStringKey

    /// The localized question displayed as the confirmation dialog's title.
    let confirmationQuestion: LocalizedStringKey

    /// Optional localized explanation displayed in the confirmation dialog.
    let supplementalMessage: LocalizedStringKey?

    var body: some View {
        Button(role: .destructive, action: { isPresentingConfirmationDialog = true }) {
            HStack {
                Spacer()
                Text(buttonText)
                Spacer()
            }
        }
                .confirmationDialog(
                        confirmationQuestion,
                        isPresented: $isPresentingConfirmationDialog,
                        titleVisibility: .visible) {
                    Button(buttonText, role: .destructive, action: action)
                } message: {
                    if let supplementalMessage { Text(supplementalMessage) }
                }
    }

    @State private var isPresentingConfirmationDialog = false

    // MARK: - Methods

    /// Performs the destructive operation after confirmation.
    var action: () -> Void

}


// MARK: DeleteButton_Previews

class DeleteButton_Previews: PreviewProvider {

    // MARK: - Static properties

    static var previews: some View {
        NavigationView {
            List {
                Section {
                    DeleteButton(
                            buttonText: "Delete all the things!",
                            confirmationQuestion: "Really delete all the things?") {}
                }
            }
        }
    }

}
