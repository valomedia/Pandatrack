//
//  View+enabled.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: View

extension View {

    // MARK: + enabled

    /// Enables interaction when true by applying the inverse value to SwiftUI's disabled modifier.
    ///
    /// A disabled ancestor still prevents interaction.
    @ViewBuilder func enabled(_ enabled: Bool) -> some View {
        disabled(!enabled)
    }
}
