//
//  ThemePicker.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: ThemePickerView

/// Presents theme swatches in a navigation-link picker, mapping the “None” choice to nil.
struct ThemePicker: View {

    // - Properties

    /// The assigned theme; `nil` means no explicit theme rather than `Theme.none`.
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
