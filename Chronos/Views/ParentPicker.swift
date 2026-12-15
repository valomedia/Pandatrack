//
//  ParentPicker.swift
//  Chronos
//

import Foundation
import SwiftUI
import CoreData


// MARK: ParentPicker

/// Reparents a tree node using a hierarchical picker while preventing cycles.
///
/// Selecting a descendant detaches the intervening immediate child to the root
/// before assigning the new parent; selecting the node itself is ignored.
struct ParentPicker<Entity: NSManagedObject & Tree>: View {

    // MARK: - Life cycle methods

    /// Creates a parent picker for a node with a custom navigation-link label.
    init<Content: View>(entity: Entity, @ViewBuilder content: @escaping () -> Content) {
        self.entity = entity
        self.content = { AnyView(content()) }
    }

    // MARK: - Properties

    /// The node whose parent is edited, hidden from its own picker choices.
    @ObservedObject var entity: Entity

    var body: some View {
        TreePicker(
                entity: Binding(
                        get: { entity.parent },
                        set: { newValue in
                            // If the new parent is descended from a child of this Entity, move the child to the root
                            // level, to resolve the circle.
                            if let newValue {
                                var parent = newValue
                                while let grandparent = parent.parent {
                                    if grandparent == entity {
                                        parent.parent = nil
                                    } else {
                                        parent = grandparent
                                    }
                                }
                            }

                            // If trying to make something its own parent, outright ignore the change (it should not be
                            // possible to actually cause this, since the Entity itself is hidden from the TreePicker).
                            guard newValue != entity else { return }
                            entity.parent = newValue
                        }),
                title: "Folder",
                hiddenEntities: [entity]
        ) {
            content()
        }
    }

    // MARK: - Methods

    /// Builds the label that opens the parent-selection screen.
    var content: () -> AnyView

}


// MARK: ParentPicker_Previews

/// Undocumented.
///
/// - Todo: Document
///
class ParentPicker_Previews: PreviewProvider {

    // MARK: - Static properties

    static var previews: some View {
        let project: Project = try! moc.fetch(Project.makeFetchRequest()).first { $0.name == "ACME" }!
        NavigationView {
            List {
                ParentPicker(entity: project) { ProjectView(project: project.parent) }
                        .environment(\.managedObjectContext, moc)
            }
        }
    }

}
