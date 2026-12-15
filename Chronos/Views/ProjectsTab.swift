//
//  ProjectsTab.swift
//  Chronos
//

import Foundation
import SwiftUI


// MARK: ProjectsTab

/// Browses the project hierarchy with detail navigation and a confirmation-scoped creation modal.
struct ProjectsTab: View {

    // MARK: - Properties

    var body: some View {
        NavigationView {
            TreeView<Project>(depth: 2) { project in ProjectDetailView(project: project) }
                    .navigationTitle("Projects")
                    .floatingActionButton { isPresentingNewProject = true }
                    .modal("New Project", isPresented: $isPresentingNewProject, onOpen: { newProject = Project(moc) }) {
                        if let newProject {
                            ProjectDetailView(project: newProject)
                        }
                    }
        }
    }

    /// The new Project being created, if any.
    ///
    @State private var newProject: Project?

    /// Whether the sheet showing the ProjectDetailEditView is visible.
    ///
    @State private var isPresentingNewProject = false

    @Environment(\.managedObjectContext)
    private var moc

}


// MARK: ProjectsTab_Previews

class ProjectsTab_Previews: PreviewProvider {

    // MARK: - Static properties

    static var previews: some View {
        ProjectsTab().environment(\.managedObjectContext, moc)
    }

}
