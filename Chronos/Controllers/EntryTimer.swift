//
//  EntryTimer.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: EntryTimer

/// Manages the tracked entry and publishes its elapsed time and Pomodoro progress.
///
class EntryTimer: ObservableObject {

    // MARK: - Static properties

    static let preview: EntryTimer? = {
        let moc = PersistenceController.preview?.container.viewContext
        let entryTimer = moc.map(EntryTimer.init)
        return entryTimer
    }()

    // MARK: - Life cycle methods

    /// Initializes elapsed state and reconciles persisted running entries in the supplied context.
    ///
    /// Recovery can complete and delete stale running records.
    /// If fetching running entries fails, no entry is selected.
    /// - Parameter moc: The context used to fetch, create, complete, and delete tracked entries.
    init(_ moc: NSManagedObjectContext) {
        self.moc = moc
        reset()

        // Clean up running entries
        guard let runningEntries = try? moc.fetch(RunningEntry.makeFetchRequest()).sorted(by: \.start) else { return }
        let staleRunningEntries = runningEntries.reversed().dropFirst()
        staleRunningEntries.forEach { _ = CompletedEntry(moc, from: $0) }
        moc.noUndo { staleRunningEntries.forEach(moc.delete) }
        if let currentRunningEntry = runningEntries.first { track(currentRunningEntry) }
    }

    // MARK: - Properties

    /// The running entry's theme, or `Theme.none` when no entry is tracked.
    ///
    var theme: Theme { runningEntry?.theme ?? Theme.none }

    /// The PomodoroTimer for this entry.
    ///
    @Published var pomodoroTimer: PomodoroTimer?

    /// The number of seconds the entry has been running for.
    ///
    @Published var secondsElapsed: Int?

    /// The number of minutes the entry has been running for.
    ///
    @Published var minutesElapsed: Int?

    /// The number of hours the entry has been running for.
    ///
    @Published var hoursElapsed: Int?

    /// The elapsed time formatted as hh:mm:ss.
    ///
    @Published var timeElapsedString = ""

    /// The elapsed time in words.
    ///
    @Published var timeElapsedAccessibilityLabel = ""

    /// Whether scheduled elapsed-time updates are stopped.
    ///
    /// This flag is independent of whether an entry is being tracked.
    /// Check `isRunning` or `runningEntry` for that state.
    ///
    @Published var timerStopped = true

    /// The Entry that is running.
    ///
    @Published var runningEntry: RunningEntry?

    /// Whether an entry is running.
    ///
    var isRunning: Bool {
        runningEntry != nil
    }

    private let moc: NSManagedObjectContext
    private let frequency = 1.0 / 60.0

    private var timer: Timer?

    // MARK: - Methods

    /// Resets the current entry and tracks the supplied entry, creating a blank one if it is `nil`.
    ///
    /// Entry creation runs with undo registration disabled.
    /// Pass the creation expression directly so it is evaluated inside that scope.
    /// Refreshes elapsed values and creates a Pomodoro timer without starting scheduled updates.
    /// - Parameter entry: An expression supplying the running entry to track.
    /// - Returns: The selected or newly created running entry.
    ///
    @discardableResult func track(_ entry: @autoclosure () -> RunningEntry?) -> RunningEntry {
        reset()
        let newEntry = moc.noUndo(entry) ?? moc.noUndo { RunningEntry(moc) }
        runningEntry = newEntry
        pomodoroTimer = PomodoroTimer(startDate: newEntry.start)
        update()
        return newEntry
    }

    /// Resets the current entry and creates a running entry with the supplied details.
    ///
    /// - Parameters:
    ///   - name: The entry name, or `nil` for an empty name.
    ///   - start: The starting date, or `nil` to use the current time.
    ///   - project: The project to associate with the entry, if any.
    ///   - tags: The tags to assign to the entry, if any.
    /// - Returns: The newly tracked running entry.
    ///
    @discardableResult func track(
            name: String? = nil,
            start: Date? = nil,
            project: Project? = nil,
            tags: Set<Tag>? = nil
    ) -> RunningEntry {
        track(RunningEntry(moc, name: name, start: start, project: project, tags: tags))
    }

    /// Starts a new entry now using a completed entry's name, project, and tags.
    ///
    /// Resets any currently tracked entry before creating the continuation.
    /// - Parameter entry: The completed entry whose details are copied.
    /// - Returns: The newly tracked running entry.
    ///
    @discardableResult func track(continueFrom entry: CompletedEntry) -> RunningEntry {
        track(RunningEntry(moc, continueFrom: entry))
    }

    /// Completes the tracked entry, deletes its running record, and clears published tracking state.
    ///
    /// Deletion bypasses undo registration, and elapsed values return to zero.
    /// This does not stop scheduled elapsed-time updates.
    /// - Returns: The completed entry, or `nil` when no entry was tracked.
    ///
    @discardableResult func reset() -> CompletedEntry? {
        defer {
            moc.noUndo { runningEntry.map(moc.delete) }
            secondsElapsed = 0
            minutesElapsed = 0
            hoursElapsed = 0
            timeElapsedString = "00:00:00"
            timeElapsedAccessibilityLabel = "0 hours, 0 minutes, and 0 seconds"
            pomodoroTimer = nil
            runningEntry = nil
        }

        guard let runningEntry = runningEntry else { return nil }
        return CompletedEntry(moc, from: runningEntry)
    }

    /// Resets the tracked entry, or starts a blank entry when none is running.
    ///
    func toggle() {
        _ = runningEntry == nil ? track() : reset()
    }

    /// Starts or stops scheduled elapsed-time updates without changing the tracked entry.
    ///
    /// - Parameter timerShouldBeStopped: `true` to stop updates, or `false` to start them if stopped.
    ///
    func setTimer(timerShouldBeStopped: Bool) {
        timerShouldBeStopped ? stopTimer() : startTimer()
    }

    /// Starts refreshing elapsed values at a scheduled interval of 1/60 second unless already active.
    ///
    /// Updates have no effect when no entry is tracked.
    /// This does not create or resume an entry.
    ///
    func startTimer() {
        guard timerStopped else { return }

        timer = Timer.scheduledTimer(withTimeInterval: frequency, repeats: true) { [weak self] timer in
            guard let self = self else {
                return
            }
            self.update()
        }
        timerStopped = false
    }

    /// Stops scheduled elapsed-time updates without completing or pausing the tracked entry.
    ///
    /// Use this to avoid updates while elapsed time is not visible.
    ///
    func stopTimer() {
        timer?.invalidate()
        timer = nil
        timerStopped = true
    }

    private func update() {
        guard let runningEntry = runningEntry else { return }

        let secondsElapsed = Int(runningEntry.duration)
        self.secondsElapsed = secondsElapsed

        let minutesElapsed = secondsElapsed / 60
        self.minutesElapsed = minutesElapsed

        let hoursElapsed = minutesElapsed / 60
        self.hoursElapsed = hoursElapsed

        let hh = hoursElapsed
        let mm = minutesElapsed % 60
        let ss = secondsElapsed % 60

        timeElapsedString = String(format: "%02d:%02d:%02d", hh, mm, ss)
        timeElapsedAccessibilityLabel = "\(hh) hours, \(mm) minutes, and \(ss) seconds"
    }

}
