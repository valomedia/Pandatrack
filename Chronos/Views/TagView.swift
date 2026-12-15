//
//  TagView.swift
//  Chronos
//

import Foundation
import SwiftUI
import ObservedOptionalObject


// MARK: TagView

/// Displays a tag's full path with a number symbol, or “No Tag” for a missing assignment.
struct TagView: View {

    // MARK: - Properties

    /// The Tag being shown by this View.
    ///
    @ObservedOptionalObject var tag: Tag?

    var body: some View {
        Label(tag?.path ?? "No Tag", systemImage: "number")
    }

}


// MARK: TagView_Previews

class TagView_Previews: PreviewProvider {

    // MARK: Static properties

    static var previews: some View {
        NavigationView {
            List { try! TagView(tag: moc.fetch(Tag.makeFetchRequest()).first { $0.name == "Foo" }!) }
        }
    }

}
