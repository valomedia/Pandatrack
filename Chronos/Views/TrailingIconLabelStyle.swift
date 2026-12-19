//
//  TrailingIconLabelStyle.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: TrailingIconLabelStyle

/// Places a label's icon after its title in a fixed-width icon column.
struct TrailingIconLabelStyle: LabelStyle {

    // MARK: Methods

    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.title
            configuration.icon.frame(width: 10)
        }
    }

}


// MARK: LabelStyle

extension LabelStyle where Self == TrailingIconLabelStyle {

    // MARK: + TrailingIconLabelStyle

    /// A label style with a trailing icon in a ten-point-wide column.
    static var trailingIcon: Self { Self() }

}
