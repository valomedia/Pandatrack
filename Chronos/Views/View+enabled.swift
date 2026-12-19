//
//  View+enabled.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: View

extension View {

    // MARK: + enabled

    /// Allows interaction when `enabled` is true by applying the inverse disabled state.
    ///
    /// An enclosing view's disabled state can still prevent interaction.
    @ViewBuilder func enabled(_ enabled: Bool) -> some View {
        disabled(!enabled)
    }
}
