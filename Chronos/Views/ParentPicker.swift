//
//  ParentPicker.swift
//  Chronos
//

import Foundation
import SwiftUI
import CoreData


// MARK: ParentPicker

/// Changes an entity's parent while preventing self-parenting and repairing descendant cycles.
struct ParentPicker<Entity: NSManagedObject & Tree>: View {

    // MARK: - Life cycle methods

    /// Creates a parent picker whose navigation label is supplied by the caller.
    ///
    /// - Parameters:
    ///   - entity: The entity whose parent will change; it is hidden from the selection rows.
    ///   - content: Builds the label shown before navigating to the hierarchy.
    init<Content: View>(entity: Entity, @ViewBuilder content: @escaping () -> Content) {
        self.entity = entity
        self.content = { AnyView(content()) }
    }

    // MARK: - Properties

    /// The entity whose parent relationship is edited by the picker.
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

    /// Builds the label for the parent-selection navigation link.
    var content: () -> AnyView

}


// MARK: ParentPicker_Previews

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
