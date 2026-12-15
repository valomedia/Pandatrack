//
//  SampleData.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: Entry

extension CompletedEntry {

    // MARK: + sampleData

    /// Inserts eight sample entries for yesterday and the preceding day without saving the context.
    ///
    /// Create project and tag sample data first to populate the relationships matched by name.
    /// Missing matches leave those relationships empty.
    /// Dates use `Calendar.current` and assume the requested local times can be constructed.
    /// Repeated calls insert additional entries.
    ///
    /// - Parameter context: The context receiving the sample entries and supplying projects and tags.
    /// - Returns: The inserted completed entries.
    /// - Throws: Errors fetching existing projects or tags.
    ///
    @discardableResult
    @SetBuilder<CompletedEntry>
    static func sampleData(for context: NSManagedObjectContext) throws -> Set<CompletedEntry> {
        let projects = try Set(context.fetch(Project.makeFetchRequest()))
        let tags = try Set(context.fetch(Tag.makeFetchRequest()))

        let theDayBefore = Calendar.current.date(byAdding: .day, value: -1, to: Date.startOfYesterday)!

        CompletedEntry(
                context,
                name: "Thingamaboob development",
                interval: DateInterval(
                        start: Calendar.current.date(bySettingHour: 09, minute: 00, second: 00, of: theDayBefore)!,
                        end:   Calendar.current.date(bySettingHour: 12, minute: 00, second: 00, of: theDayBefore)!),
                project: projects.first { $0.name == "Transmogrifier"})
        CompletedEntry(
                context,
                name: "Work on top secret gizmo",
                interval: DateInterval(
                        start: Calendar.current.date(bySettingHour: 13, minute: 00, second: 00, of: theDayBefore)!,
                        end:   Calendar.current.date(bySettingHour: 15, minute: 00, second: 00, of: theDayBefore)!),
                project: projects.first { $0.name == "Transmogrifier" },
                tags: tags.filter { $0.name == "Secret" })
        CompletedEntry(
                context,
                name: "Conference call",
                interval: DateInterval(
                        start: Calendar.current.date(bySettingHour: 15, minute: 30, second: 00, of: theDayBefore)!,
                        end:   Calendar.current.date(bySettingHour: 16, minute: 45, second: 00, of: theDayBefore)!),
                project: projects.first { $0.name == "Tailspin Toys" },
                tags: tags.filter { $0.name == "Client Work" })
        CompletedEntry(
                context,
                name: "Meeting of the secret illuminati",
                interval: DateInterval(
                        start: Calendar.current.date(bySettingHour: 19, minute: 30, second: 00, of: theDayBefore)!,
                        end:   Calendar.current.date(bySettingHour: 22, minute: 30, second: 00, of: theDayBefore)!),
                project: projects.first { $0.name == "Froobnicator" },
                tags: tags.filter { $0.name == "Secret" })
        CompletedEntry(
                context,
                name: "Conference call",
                interval: DateInterval(
                        start: Calendar.current.date(bySettingHour: 10, minute: 00, second: 00, of: Date.startOfYesterday)!,
                        end:   Calendar.current.date(bySettingHour: 11, minute: 00, second: 00, of: Date.startOfYesterday)!),
                project: projects.first { $0.name == "Froobnicator" },
                tags: tags.filter { $0.name == "Secret" || $0.name == "Client Work" })
        CompletedEntry(
                context,
                name: "Start development",
                interval: DateInterval(
                        start: Calendar.current.date(bySettingHour: 11, minute: 00, second: 00, of: Date.startOfYesterday)!,
                        end:   Calendar.current.date(bySettingHour: 13, minute: 00, second: 00, of: Date.startOfYesterday)!),
                project: projects.first { $0.name == "Chronos" })
        CompletedEntry(
                context,
                name: "Touch base",
                interval: DateInterval(
                        start: Calendar.current.date(bySettingHour: 14, minute: 00, second: 00, of: Date.startOfYesterday)!,
                        end:   Calendar.current.date(bySettingHour: 14, minute: 15, second: 00, of: Date.startOfYesterday)!),
                project: projects.first { $0.name == "Tailspin Toys" },
                tags: tags.filter { $0.name == "Client Work" })
        CompletedEntry(
                context,
                name: "Take over the world",
                interval: DateInterval(
                        start: Calendar.current.date(bySettingHour: 18, minute: 00, second: 00, of: Date.startOfYesterday)!,
                        end:   Calendar.current.date(bySettingHour: 21, minute: 00, second: 00, of: Date.startOfYesterday)!),
                project: projects.first { $0.name == "Private" })
    }

}


// MARK: Project

extension Project {

    // MARK: + sampleData

    /// Inserts a sample project hierarchy with business and private roots without saving the context.
    ///
    /// Includes themed client projects and named children used by the completed-entry samples.
    /// Repeated calls insert another hierarchy rather than reusing existing projects.
    ///
    /// - Parameter context: The context receiving the sample projects.
    /// - Returns: The two root projects; their descendants are also inserted in the context.
    ///
    @discardableResult
    @SetBuilder<Project>
    static func sampleData(for context: NSManagedObjectContext) -> Set<Project> {
        Project(context, name: "Business") {
            Project(context, name: "ACME", theme: .indigo) {
                Project(context, name: "Transmogrifier")
                Project(context, name: "Froobnicator")
            }
            Project(context, name: "Contoso", theme: .orange) {
                Project(context, name: "Chronos")
            }
            Project(context, name: "Tailspin Toys", theme: .purple)
        }
        Project(context, name: "Private")
    }

}


// MARK: Tag

extension Tag {

    // MARK: + sampleData

    /// Inserts sample tags with a secret-tag hierarchy and a client-work tag without saving the context.
    ///
    /// Repeated calls insert another hierarchy rather than reusing existing tags.
    ///
    /// - Parameter context: The context receiving the sample tags.
    /// - Returns: The two root tags; the secret tag's children are also inserted in the context.
    ///
    @discardableResult
    @SetBuilder<Tag>
    static func sampleData(for context: NSManagedObjectContext) -> Set<Tag> {
        Tag(context, name: "Secret") {
            Tag(context, name: "Foo")
            Tag(context, name: "Bar")
            Tag(context, name: "Baz")
        }
        Tag(context, name: "Client Work")
    }

}
