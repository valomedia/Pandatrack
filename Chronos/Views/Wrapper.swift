//
//  Wrapper.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Wrapper

/// Wraps view-builder content as a single view without adding layout or decoration.
struct Wrapper<Content: View>: View {

    // MARK: - Life cycle methods

    /// Creates a wrapper that evaluates the supplied builder whenever its body is evaluated.
    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    // MARK: - Properties

    var body: some View {
        content()
    }

    // MARK: - Methods

    /// Builds the wrapped view, including conditional or multi-view content.
    var content: () -> Content

}
