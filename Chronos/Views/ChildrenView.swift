//
//  ChildrenView.swift
//  Chronos
//

import Foundation
import SwiftUI
import CoreData


// MARK: ChildrenView

/// Lists a tree node's immediate children alphabetically as navigation links.
///
/// Omits the entire section when the node has no children.
struct ChildrenView<Entity: NSManagedObject & Tree, Header: View, Content: View>: View {

    // MARK: - Life cycle methods

    /// Creates a section with a destination builder for each child and a custom header.
    init(entity: Entity, @ViewBuilder content: @escaping (Entity) -> Content, header: @escaping () -> Header) {
        self.header = header
        self.entity = entity
        self.content = content
    }

    // MARK: - Properties

    /// The node whose immediate children are listed.
    let entity: Entity

    var body: some View {
        if entity.children.isEmpty {
            EmptyView()
        } else {
            Section(header: header()) {
                ForEach(entity.children.sorted(by: \.name)) { entity in
                    NavigationLink {
                        content(entity)
                    } label: {
                        Label(entity.name, systemImage: "arrow.turn.down.right")
                    }
                }
            }
        }
    }

    // MARK: - Methods

    /// Builds the navigation destination for a selected child.
    let content: (Entity) -> Content

    /// Builds the section header when at least one child exists.
    let header: () -> Header

}


// MARK: + init

extension ChildrenView where Header == Text {

    /// Creates child navigation links under a nonlocalized string header.
    init<S>(_ text: S, entity: Entity, content: @escaping (Entity) -> Content) where S: StringProtocol {
        self.init(entity: entity, content: content) { Text(text) }
    }

    /// Creates child navigation links under a localized section header.
    init(_ text: LocalizedStringKey, entity: Entity, content: @escaping (Entity) -> Content) {
        self.init(entity: entity, content: content) { Text(text) }
    }

}


// MARK: ChildrenView_Previews

class ChildrenView_Previews: PreviewProvider {

    // MARK: - Static properties

    static var previews: some View {
        NavigationView {
            List {
                try! ChildrenView(
                        "Subprojects",
                        entity: moc.fetch(Project.makeFetchRequest()).first { $0.name == "ACME" }!
                ) { project in
                    ProjectDetailView(project: project)
                }
            }
        }
    }

}
