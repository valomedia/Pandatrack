//
//  Color+secondaryBackground.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Color

extension Color {

    // MARK: + secondaryBackground

    /// UIKit's adaptive secondary background color for content layered over the main surface.
    ///
    static var secondaryBackground: Color {
        Color(UIColor.secondarySystemBackground)
    }

}