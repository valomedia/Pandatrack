//
//  Theme.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Theme

/// A named color-asset theme with a contrasting foreground color for project and entry UI.
enum Theme: String, CaseIterable, Identifiable, Codable, CustomStringConvertible, Equatable {
    /// The default theme, using the primary foreground and the `none` color asset.
    case none
    /// The bubblegum background asset with black foreground content.
    case bubblegum
    /// The buttercup background asset with black foreground content.
    case buttercup
    /// The indigo background asset with white foreground content.
    case indigo
    /// The lavender background asset with black foreground content.
    case lavender
    /// The magenta background asset with white foreground content.
    case magenta
    /// The navy background asset with white foreground content.
    case navy
    /// The orange background asset with black foreground content.
    case orange
    /// The oxblood background asset with white foreground content.
    case oxblood
    /// The periwinkle background asset with black foreground content.
    case periwinkle
    /// The poppy background asset with black foreground content.
    case poppy
    /// The purple background asset with white foreground content.
    case purple
    /// The seafoam background asset with black foreground content.
    case seafoam
    /// The sky background asset with black foreground content.
    case sky
    /// The tan background asset with black foreground content.
    case tan
    /// The teal background asset with black foreground content.
    case teal
    /// The yellow background asset with black foreground content.
    case yellow

    /// Selects the default `none` theme.
    init() {
        self = .none
    }

    // MARK: - Properties

    /// A contrasting black or white foreground, or the primary foreground for `none`.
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

    /// The capitalized raw value used as a display name, without localization lookup.
    var name: String {
        rawValue.capitalized
    }

    /// The raw asset name used as the theme's stable identity.
    var id: String {
        rawValue
    }

    /// The theme's display name.
    var description: String {
        name
    }

}
