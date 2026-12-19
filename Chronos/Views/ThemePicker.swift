//
//  ThemePicker.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: ThemePickerView

/// Selects a theme from navigation-linked swatches, including an option to clear the theme.
struct ThemePicker: View {

    // - Properties

    /// The selected theme; choosing the `Theme.none` row writes `nil`.
    @Binding var selection: Theme?

    var body: some View {
        HStack {
            Picker(selection: $selection) {
                ForEach(Theme.allCases) { theme in
                    HStack {
                        // Dummy text to make SwiftUI draw the list item separators all the way across.
                        Text("")
                        ThemeView(theme: theme).padding(.leading)
                    }
                            .tag((theme != Theme.none).then(theme))
                }
            } label: {
                Label {
                    Text("Theme").padding(.horizontal)
                } icon: {
                    Image(systemName: "paintpalette").foregroundColor(.accentColor)
                }
                        .labelStyle(.titleAndIcon)
            }
                    .pickerStyle(.navigationLink)
        }
    }

}


// MARK: ThemePicker_Previews

class ThemePicker_Previews: PreviewProvider {

    // MARK: - Static properties

    static var previews: some View {
        NavigationView {
            Form {
                List { ThemePicker(selection: .constant(.teal)) }
            }
        }
    }

}
