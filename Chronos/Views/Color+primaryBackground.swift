//
//  Color+primaryBackground.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Color

extension Color {

    // MARK: + primaryBackground

    /// UIKit's adaptive system background color for the main content surface.
    ///
    static var primaryBackground: Color {
        Color(UIColor.systemBackground)
    }

}