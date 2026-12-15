//
//  ErrorView.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: ErrorView

/// Presents an error's localized description and recovery guidance with a dismiss button.
struct ErrorView: View {

    // MARK: - Properties

    /// The error and user-facing guidance to display.
    let errorWrapper: ErrorWrapper

    var body: some View {
        NavigationView {
            NoContentView(
                    title: "An error has occurred!",
                    headline: errorWrapper.error.localizedDescription,
                    caption: errorWrapper.guidance)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Dismiss") {
                                dismiss()
                            }
                        }
                    }
        }
    }

    @Environment(\.dismiss)
    private var dismiss

}


// MARK: ErrorView_Previews

class ErrorView_Previews: PreviewProvider {

    enum SampleError: Error {
        case errorRequired
    }

    // MARK: - Static properties

    static var wrapper: ErrorWrapper {
        ErrorWrapper(error: SampleError.errorRequired, guidance: "You can safely ignore this error.")
    }

    static var previews: some View {
        ErrorView(errorWrapper: wrapper)
    }

}
