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

    /// Creates a localized deletion button and confirmation dialog with an optional explanation.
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

    /// The localized label shared by the initial and confirming destructive buttons.
    let buttonText: LocalizedStringKey

    /// The localized question displayed as the confirmation dialog's visible title.
    let confirmationQuestion: LocalizedStringKey

    /// An optional localized explanation below the confirmation question.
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

    /// Runs only when the destructive action is confirmed, not when the dialog opens.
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
