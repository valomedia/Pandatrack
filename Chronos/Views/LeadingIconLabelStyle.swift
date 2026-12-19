//
//  LeadingIconLabelStyle.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: LeadingIconLabelStyle

/// Places a label's icon before its title in a fixed-width icon column.
struct LeadingIconLabelStyle: LabelStyle {

    // MARK: Methods

    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.icon.frame(width: 10)
            configuration.title
        }
    }

}

// MARK: LabelStyle

// MARK: + LeadingIconLabelStyle

extension LabelStyle where Self == LeadingIconLabelStyle {

    // MARK: - Static properties

    /// A label style with a leading icon in a ten-point-wide column.
    static var leadingIcon: Self {
        Self()
    }

}
