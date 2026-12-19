//
//  EntryProjectEditView.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: EntryProjectEditView

/// Selects or clears an entry's project through the project hierarchy.
struct EntryProjectEditView: View {

    // MARK: - Properties

    /// The entry's selected project, or `nil` when no project is assigned.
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
