//
//  TreePicker.swift
//  Chronos
//

import Foundation
import SwiftUI
import CoreData


// MARK: TreePicker

/// Opens a searchable tree-selection screen from a custom navigation-link label.
struct TreePicker<Entity: NSManagedObject & Tree>: View {

    // MARK: - Life cycle methods

    /// Creates a picker that updates an optional node binding and omits specified choice rows.
    ///
    /// Hidden nodes' descendants can still appear in the hierarchy.
    init<Content: View>(
            entity: Binding<Entity?>,
            title: String = Entity.entityName,
            hiddenEntities: [Entity]? = nil,
            @ViewBuilder content: @escaping () -> Content) {
        _entity = entity
        self.title = title
        self.hiddenEntities = hiddenEntities ?? []
        self.content = { AnyView(content()) }
    }

    // MARK: - Properties

    /// The selected node, or `nil` when the user clears the assignment.
    @Binding var entity: Entity?

    /// The destination's navigation title, defaulting to the entity type's name.
    let title: String

    /// Nodes excluded as selectable rows without excluding their descendants.
    let hiddenEntities: [Entity]

    var body: some View {
        NavigationLink(
                destination: TreeView(entity: $entity, hiddenEntities: hiddenEntities).navigationBarTitle(title)
        ) {
            content()
        }
    }

    // MARK: - Methods

    /// Builds the navigation-link label, typically a summary of the current selection.
    var content: () -> AnyView

}


// MARK: TreePicker_Previews

class TreePicker_Previews: PreviewProvider {

    // MARK: - Static properties

    static var previews: some View {
        let project = try! Binding.constant(moc.fetch(Project.makeFetchRequest()).first { $0.name == "ACME" })
        NavigationView {
            List {
                TreePicker(entity: project) {
                    ProjectView(project: project.wrappedValue)
                }
            }
        }
                .environment(\.managedObjectContext, moc)
    }

}
