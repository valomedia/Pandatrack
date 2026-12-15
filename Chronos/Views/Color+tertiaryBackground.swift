//
//  Color+tertiaryBackground.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Color

extension Color {

    // MARK: + tertiaryBackground

    /// UIKit's adaptive tertiary background color for content layered over a secondary surface.
    ///
    static var tertiaryBackground: Color {
        Color(UIColor.tertiarySystemBackground)
    }

}