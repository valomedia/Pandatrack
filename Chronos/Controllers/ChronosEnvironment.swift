//
//  ChronosEnvironment.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: ChronosEnvironment

/// Coordinates context saving, undo groups, and shared error and sharing state.
class ChronosEnvironment: ObservableObject {

    // MARK: - Static properties

    static let preview: ChronosEnvironment? = {
        let moc = PersistenceController.preview?.container.viewContext
        let env = moc.map(ChronosEnvironment.init)
        return env
    }()

    // MARK: - Life cycle methods

    /// Stores the context and observes undo-manager notifications to publish undo and redo availability.
    ///
    /// - Parameter moc: The managed object context whose changes `save()` persists.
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

    /// The shared undo manager used to group, undo, and redo application edits.
    ///
    @Published
    private(set) var undoManager = UndoManager()

    /// Whether an undo group is open for confirmation or discarding.
    ///
    /// This flag does not prevent `save()` from persisting the context.
    ///
    @Published private(set) var waitingForConfirmation = false

    /// The error and presentation context to show to the user, if any.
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

    /// Schedules a save on the managed object context's queue.
    ///
    /// A save failure terminates the application with the unresolved Core Data error.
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

    /// Opens an undo group for changes to be accepted or discarded together.
    ///
    /// Confirms any existing pending group before opening the new one.
    ///
    func waitForConfirmation() {
        if waitingForConfirmation { confirmChanges() }
        waitingForConfirmation = true
        undoManager.beginUndoGrouping()
    }

    /// Accepts the pending edits by closing their undo group without saving the context.
    ///
    /// Does nothing when no group is awaiting confirmation.
    ///
    func confirmChanges() {
        guard waitingForConfirmation else { return }
        waitingForConfirmation = false
        undoManager.endUndoGrouping()
    }

    /// Closes and undoes the pending group of edits without saving the context.
    ///
    /// Does nothing when no group is awaiting confirmation.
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
    /// and records the operations on the redo stack as a single group.  If there is nothing to undo, this is a no-op.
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
