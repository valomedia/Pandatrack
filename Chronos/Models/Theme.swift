//
//  Theme.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Theme

/// An asset-backed project palette with a matching foreground color for readable content.
enum Theme: String, CaseIterable, Identifiable, Codable, CustomStringConvertible, Equatable {
    /// The default background asset paired with the app's primary foreground color.
    case none
    /// The bubblegum background asset paired with black content.
    case bubblegum
    /// The buttercup background asset paired with black content.
    case buttercup
    /// The indigo background asset paired with white content.
    case indigo
    /// The lavender background asset paired with black content.
    case lavender
    /// The magenta background asset paired with white content.
    case magenta
    /// The navy background asset paired with white content.
    case navy
    /// The orange background asset paired with black content.
    case orange
    /// The oxblood background asset paired with white content.
    case oxblood
    /// The periwinkle background asset paired with black content.
    case periwinkle
    /// The poppy background asset paired with black content.
    case poppy
    /// The purple background asset paired with white content.
    case purple
    /// The seafoam background asset paired with black content.
    case seafoam
    /// The sky background asset paired with black content.
    case sky
    /// The tan background asset paired with black content.
    case tan
    /// The teal background asset paired with black content.
    case teal
    /// The yellow background asset paired with black content.
    case yellow

    /// Selects the default palette rather than a named accent palette.
    init() {
        self = .none
    }

    // MARK: - Properties

    /// The contrasting content color: black or white for accents, and primary foreground for none.
    var foregroundColor: Color {
        switch self {
        case .none:
            return .primaryForeground
        case .bubblegum, .buttercup, .lavender, .orange, .periwinkle, .poppy, .seafoam, .sky, .tan, .teal, .yellow:
            return .black
        case .indigo, .magenta, .navy, .oxblood, .purple:
            return .white
        }
    }

    /// The color asset whose name matches the theme's raw value.
    var backgroundColor: Color {
        Color(rawValue)
    }

    /// The capitalized raw name for display; this label is not localized.
    var name: String {
        rawValue.capitalized
    }

    /// The stable raw name used to identify the palette in SwiftUI collections.
    var id: String {
        rawValue
    }

    /// The same capitalized display label exposed by `name`.
    var description: String {
        name
    }

}
