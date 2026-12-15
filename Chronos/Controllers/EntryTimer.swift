//
//  EntryTimer.swift
//  Chronos
//

import Foundation
import CoreData


// MARK: EntryTimer

/// Keeps time for an Entry.
///
class EntryTimer: ObservableObject {

    // MARK: - Static properties

    /// Shared entry timer backed by sample data in debug simulator builds, or `nil` elsewhere.
    ///
    static let preview: EntryTimer? = {
        let moc = PersistenceController.preview?.container.viewContext
        let entryTimer = moc.map(EntryTimer.init)
        return entryTimer
    }()

    // MARK: - Life cycle methods

    /// Creates a stopped display timer and reconciles running entries in the supplied context.
    ///
    /// Converts all but the entry with the latest start date to completed entries,
    /// then tracks the first entry in ascending start-date order.
    /// A failed fetch leaves the timer without a tracked entry.
    /// Does not save the context or start periodic updates.
    ///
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

    /// The Theme to use.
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

    /// Whether periodic display updates are stopped.
    ///
    /// When `false`, the timer requests updates at 60 Hz independently of whether an entry is running.
    /// Check `runningEntry` to determine whether an entry is being tracked.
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

    /// Completes any tracked entry and starts tracking the supplied running entry.
    ///
    /// Evaluates `entry` with context undo registration disabled.
    /// Create the entry inside the autoclosure so its insertion is not undoable.
    /// If the closure returns `nil`, creates a blank running entry instead.
    /// Updates the displayed time immediately but does not start periodic updates or save the context.
    ///
    /// - Parameter entry: An expression supplying a running entry in this timer's context.
    /// - Returns: The running entry now being tracked.
    ///
    @discardableResult func track(_ entry: @autoclosure () -> RunningEntry?) -> RunningEntry {
        reset()
        let newEntry = moc.noUndo(entry) ?? moc.noUndo { RunningEntry(moc) }
        runningEntry = newEntry
        pomodoroTimer = PomodoroTimer(startDate: newEntry.start)
        update()
        return newEntry
    }

    /// Completes any tracked entry and creates a new running entry with the supplied details.
    ///
    /// Does not save the context or start periodic display updates.
    ///
    /// - Parameters:
    ///     - name: The entry name, or `nil` for an empty name.
    ///     - start: The start date, or `nil` for the current time.
    ///     - project: The associated project, or `nil` for no project.
    ///     - tags: The associated tags, or `nil` for no tags.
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
    /// Completes any currently tracked entry and leaves the supplied completed entry unchanged.
    /// Does not save the context or start periodic display updates.
    ///
    /// - Parameter entry: The completed entry whose details should be copied.
    /// - Returns: The newly tracked running entry.
    ///
    @discardableResult func track(continueFrom entry: CompletedEntry) -> RunningEntry {
        track(RunningEntry(moc, continueFrom: entry))
    }

    /// Completes the tracked entry, removes its running record, and resets the display to zero.
    ///
    /// Running-record deletion bypasses undo registration, but completed-entry creation does not.
    /// Clears the associated pomodoro timer without stopping periodic display updates or saving the context.
    ///
    /// - Returns: The completed entry, or `nil` if no entry was being tracked.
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

    /// Toggle this EntryTimer.
    ///
    /// This will reset() the EntryTimer, if one running, or track() a blank entry if there is none running.
    ///
    func toggle() {
        _ = runningEntry == nil ? track() : reset()
    }

    /// Starts or stops periodic display updates to match the requested stopped state.
    ///
    /// Calls `startTimer()` or `stopTimer()` without changing the tracked entry.
    ///
    /// - Parameters:
    ///     - timerShouldBeStopped: If `true`, the Timer is stopped if running. Otherwise, it is started if stopped.
    ///
    func setTimer(timerShouldBeStopped: Bool) {
        timerShouldBeStopped ? stopTimer() : startTimer()
    }

    /// Starts periodic display updates on the current run loop unless they are already active.
    ///
    /// Requests updates at 60 Hz, although elapsed values are expressed in whole seconds.
    /// Does not start an entry; updates only refresh the display when `runningEntry` is set.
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

    /// Stop counting seconds.
    ///
    /// Stops display updates to avoid churn while the timer is not visible.
    /// Does not complete or clear the tracked entry.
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
