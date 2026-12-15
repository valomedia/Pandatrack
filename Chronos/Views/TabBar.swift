//
//  TabBar.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: TabBar

/// Shows all tab cases in order, highlighting the selection and hiding during keyboard input.
struct TabBar<Tab: TabBarTab>: View, KeyboardReadable {

    // MARK: - Properties

    /// The active destination, updated when the user taps a tab.
    @Binding var selection: Tab

    var body: some View {
        Wrapper {
            if !keyboardIsVisible {
                VStack(spacing: 0) {
                    Divider()
                    HStack {
                        ForEach(Tab.allCases) { tab in
                            VStack(spacing: 5) {
                                tab.image
                                tab.text.font(.caption)
                            }
                                    .foregroundColor(tab == selection ? .accentColor : .primaryForeground)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .onTapGesture {
                                        selection = tab
                                    }
                        }
                    }
                }
                        .background(Color(Asset.tabBarBackground.color))
            }
        }
                .onReceive(keyboardPublisher) { newValue in
                    keyboardIsVisible = newValue
                }
    }

    @State private var keyboardIsVisible = false

}


// MARK: TabBar_Previews

class TabBar_Previews: PreviewProvider {

    enum Tab: String, TabBarTab {
        case foo
        case bar
        case baz

        var image: Image {
            switch self {
            case .foo: return Image(systemName: "a.circle")
            case .bar: return Image(systemName: "b.circle")
            case .baz: return Image(systemName: "c.circle")
            }
        }

        var text: Text {
            Text(rawValue.capitalized)
        }

    }

    // MARK: - Static properties

    static var previews: some View {
        TabBar(selection: .constant(Tab.foo)).previewLayout(.sizeThatFits)
    }

}
