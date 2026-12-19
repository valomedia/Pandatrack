//
//  ParentView.swift
//  Chronos
//

import Foundation
import SwiftUI
import CoreData
import ObservedOptionalObject


// MARK: ParentView

/// Displays a folder row containing an entity's name, or "None" when no parent is assigned.
struct ParentView<Entity: NSManagedObject & Tree>: View {

    // MARK: - Properties

    /// The Entity being shown by this View.
    ///
    @ObservedOptionalObject var entity: Entity?

    var body: some View {
        HStack {
            Label("Folder", systemImage: "folder")
            Spacer()
            Text(entity?.name ?? "None")
        }
                .accessibilityElement(children: .combine)
    }

}


// MARK: ParentView_Previews

class ParentView_Previews: PreviewProvider {

    // MARK: Static properties

    static var previews: some View {
        Group {
            NavigationView {
                List {
                    ParentView<Project>(entity: nil)
                }
            }
            NavigationView {
                List {
                    try! ParentView(entity: moc.fetch(Project.makeFetchRequest()).first { $0.name == "ACME" }!)
                }
            }
            NavigationView {
                List {
                    try! ParentView(entity: moc.fetch(Tag.makeFetchRequest()).first { $0.name == "Foo"}!)
                }
            }
        }
    }

}
