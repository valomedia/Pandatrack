//
//  ProjectView.swift
//  Chronos
//

import Foundation
import SwiftUI
import ObservedOptionalObject


// MARK: ProjectView

/// Displays a project as a compact path label or an expanded summary of its parent and theme.
struct ProjectView: View {

    // MARK: - Life cycle methods

    /// Creates a project summary, showing "No Project" when the project is absent.
    ///
    /// Set `compact` to show only the project's full path instead of expanded detail rows.
    init(project: Project?, compact: Bool = false) {
        _project = ObservedOptionalObject(wrappedValue: project)
        self.compact = compact
    }

    // MARK: - Properties

    /// The Project being shown by this View.
    ///
    @ObservedOptionalObject var project: Project?

    /// Whether to show the compact version of this View.
    ///
    let compact: Bool

    var body: some View {
        if compact {
            Label(project?.path ?? "No Project", systemImage: "at")
        } else {
            VStack {
                HStack {
                    Label("Project", systemImage: "at")
                    Spacer()
                    Text(project?.name ?? "No Project")
                }
                        .accessibilityElement(children: .combine)
                if let parent = project?.parent {
                    Divider()
                    ParentView(entity: parent)
                }
                if let theme = project?.theme {
                    Divider()
                    HStack {
                        Label("Theme", systemImage: "paintpalette").padding(.trailing)
                        ThemeView(theme: theme).padding(.leading)
                    }
                            .accessibilityElement(children: .combine)
                }
            }
        }
    }

}


// MARK: ProjectView_Previews

class ProjectView_Previews: PreviewProvider {

    // MARK: - Static properties

    static var previews: some View {
        NavigationView {
            List { try! ProjectView(project: moc.fetch(Project.makeFetchRequest()).first { $0.name == "ACME" }!) }
        }
    }

}
