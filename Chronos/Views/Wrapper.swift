//
//  Wrapper.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Wrapper

/// Wraps view-builder content in a concrete view without adding layout or styling.
struct Wrapper<Content: View>: View {

    // MARK: - Life cycle methods

    /// Stores a view builder to evaluate whenever the wrapper's body is rendered.
    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    // MARK: - Properties

    var body: some View {
        content()
    }

    // MARK: - Methods

    /// Builds the wrapped view hierarchy without additional containers.
    var content: () -> Content

}
