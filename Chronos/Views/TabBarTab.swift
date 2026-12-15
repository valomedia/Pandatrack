//
//  TabBarTab.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Tab

/// Describes an ordered, identifiable destination in the custom tab bar.
///
/// `allCases` supplies display order; the default identity is the raw value.
protocol TabBarTab: RawRepresentable, CaseIterable, Identifiable, Hashable
        where RawValue: Hashable, AllCases == Array<Self> {

    // MARK: - Properties

    /// The icon displayed above the destination's caption.
    var image: Image { get }

    /// The user-facing caption identifying the destination.
    var text: Text { get }

}

extension TabBarTab {

    // MARK: + id

    var id: RawValue { rawValue }

}
