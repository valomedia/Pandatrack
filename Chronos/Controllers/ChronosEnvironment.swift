//
//  ChronosEnvironment.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: ChronosEnvironment

/// Coordinates undo groups, context saves, and shared presentation state for the app.
///
class ChronosEnvironment: ObservableObject {

    // MARK: - Static properties

    /// Shared environment backed by sample data in debug simulator builds, or `nil` elsewhere.
    ///
    static let preview: ChronosEnvironment? = {
        let moc = PersistenceController.preview?.container.viewContext
        let env = moc.map(ChronosEnvironment.init)
        return env
    }()

    // MARK: - Life cycle methods

    /// Creates an environment that saves the supplied context and observes its own undo manager.
    ///
    /// The caller must assign `undoManager` to the context to register Core Data changes with it.
    ///
    init(_ moc: NSManagedObjectContext) {
        self.moc = moc
        NotificationCenter.default.addObserver(
                forNames: [
                    .NSUndoManagerDidUndoChange,
                    .NSUndoManagerDidRedoChange,
                    .NSUndoManagerDidCloseUndoGroup
                ],
                object: undoManager,
                queue: OperationQueue.main
        ) { [weak self] _ in
            guard let self else { return }
            self.canUndo = self.undoManager.canUndo
            self.canRedo = self.undoManager.canRedo
        }
    }

    // MARK: - Properties

    /// The UndoManager for the entire application.
    ///
    @Published
    private(set) var undoManager = UndoManager()

    /// Whether an undo group is awaiting confirmation or discard.
    ///
    @Published private(set) var waitingForConfirmation = false

    /// The error to present to the user, or `nil` when no error is being presented.
    ///
    @Published var errorWrapper: ErrorWrapper?

    /// Whether there is anything to undo.
    ///
    @Published var canUndo = false

    /// Whether there is anything to redo.
    ///
    @Published var canRedo = false

    /// The string representation of whatever the user is currently looking at, for sharing.
    ///
    @Published var shareString: String? = nil

    private var moc: NSManagedObjectContext

    // MARK: - Methods

    /// Save changes to the context.
    ///
    /// Schedules a save on the context's queue, even while waiting for confirmation.
    /// A save failure terminates the app with `fatalError`.
    ///
    func save() {
        moc.perform { [weak self] in
            do {
                try self?.moc.save()
            } catch let error as NSError {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
    }

    /// Marks the start of a bunch of changes that'll either be accepted or discarded as a whole.
    ///
    /// If already waiting for confirmation, closes the previous group with `confirmChanges()` first.
    ///
    func waitForConfirmation() {
        if waitingForConfirmation { confirmChanges() }
        waitingForConfirmation = true
        undoManager.beginUndoGrouping()
    }

    /// Accepts pending changes by closing their undo group without saving the context.
    ///
    /// If not waiting for confirmation, this is a no-op.
    ///
    func confirmChanges() {
        guard waitingForConfirmation else { return }
        waitingForConfirmation = false
        undoManager.endUndoGrouping()
    }

    /// Closes and undoes the pending group of changes.
    ///
    /// If not waiting for confirmation, this is a no-op.
    ///
    func discardChanges() {
        guard waitingForConfirmation else { return }
        waitingForConfirmation = false
        undoManager.endUndoGrouping()
        undo()
    }

    /// Undo the last operation.
    ///
    /// This performs the undo operations in the last top-level undo group (closing it automatically, if applicable)
    /// and records the operations on the redo stack as a single group.
    /// If there is nothing to undo, this is a no-op.
    ///
    func undo() {
        undoManager.undo()
    }

    /// Redo the last undo.
    ///
    /// This performs the redo operations in the last redo group, recording them on the undo stack as a single group.
    /// If there is nothing to redo, this is a no-op.
    ///
    func redo() {
        undoManager.redo()
    }

}
