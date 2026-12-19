//
//  TreePicker.swift
//  Chronos
//

import Foundation
import SwiftUI
import CoreData


// MARK: TreePicker

/// Opens a searchable hierarchy to select or clear an entity through a navigation link.
struct TreePicker<Entity: NSManagedObject & Tree>: View {

    // MARK: - Life cycle methods

    /// Creates a hierarchy picker with a custom navigation-link label.
    ///
    /// - Parameters:
    ///   - entity: The selected entity, or `nil` for no selection.
    ///   - title: The destination title; defaults to the entity type's name.
    ///   - hiddenEntities: Entities omitted from selection rows, without hiding descendants.
    ///   - content: Builds the link label, typically a summary of the current selection.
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

    /// The selection updated by the hierarchy, including `nil` when cleared.
    @Binding var entity: Entity?

    /// The navigation title of the selection screen.
    let title: String

    /// Entities excluded from selection rows; their descendants remain available.
    let hiddenEntities: [Entity]

    var body: some View {
        NavigationLink(
                destination: TreeView(entity: $entity, hiddenEntities: hiddenEntities).navigationBarTitle(title)
        ) {
            content()
        }
    }

    // MARK: - Methods

    /// Builds the navigation-link label for the picker.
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
