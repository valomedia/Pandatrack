//
//  ChildrenView.swift
//  Chronos
//

import Foundation
import SwiftUI
import CoreData


// MARK: ChildrenView

/// Lists an entity's immediate children alphabetically as navigation links in a section.
struct ChildrenView<Entity: NSManagedObject & Tree, Header: View, Content: View>: View {

    // MARK: - Life cycle methods

    /// Creates a child section with custom destinations and a header.
    ///
    /// The section is omitted when `entity` has no children.
    /// `content` builds each child's destination, and `header` builds the section heading.
    init(entity: Entity, @ViewBuilder content: @escaping (Entity) -> Content, header: @escaping () -> Header) {
        self.header = header
        self.entity = entity
        self.content = content
    }

    // MARK: - Properties

    /// The parent whose immediate children appear in the section.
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

    /// Builds the navigation destination for a child entity.
    let content: (Entity) -> Content

    /// Builds the heading shown above the child links.
    let header: () -> Header

}


// MARK: + init

extension ChildrenView where Header == Text {

    /// Creates a child section with a literal text heading and custom child destinations.
    init<S>(_ text: S, entity: Entity, content: @escaping (Entity) -> Content) where S: StringProtocol {
        self.init(entity: entity, content: content) { Text(text) }
    }

    /// Creates a child section with a localized heading and custom child destinations.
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
