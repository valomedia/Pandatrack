//
//  TabBarTab.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: Tab

/// Defines an ordered, identifiable set of destinations for the custom tab bar.
protocol TabBarTab: RawRepresentable, CaseIterable, Identifiable, Hashable
        where RawValue: Hashable, AllCases == Array<Self> {

    // MARK: - Properties

    /// The icon displayed for this destination in the tab bar.
    var image: Image { get }

    /// The caption displayed beneath the destination's icon.
    var text: Text { get }

}

extension TabBarTab {

    // MARK: + id

    var id: RawValue { rawValue }

}
