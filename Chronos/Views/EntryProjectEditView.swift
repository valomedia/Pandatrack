//
//  EntryProjectEditView.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: EntryProjectEditView

/// Opens a hierarchical project picker from an entry's current project card.
struct EntryProjectEditView: View {

    // MARK: - Properties

    /// The entry's project assignment; `nil` represents no assigned project.
    @Binding var project: Project?

    var body: some View {
        TreePicker(entity: $project) {
            ProjectView(project: project)
        }
    }

}


// MARK: EntryProjectEditView_Previews

class EntryProjectEditView_Previews: PreviewProvider {

    // MARK: - Static properties

    static var previews: some View {
        NavigationView {
            List {
                try! EntryProjectEditView(
                        project: .constant(moc.fetch(Project.makeFetchRequest()).first { $0.name == "ACME" })
                )
            }
        }
    }

}
