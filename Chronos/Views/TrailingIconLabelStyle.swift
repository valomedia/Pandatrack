//
//  TrailingIconLabelStyle.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: TrailingIconLabelStyle

/// Places a label's icon in a ten-point-wide column after its title.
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

    /// A label style that aligns trailing icons in a fixed-width column.
    static var trailingIcon: Self { Self() }

}
