//
//  PomodoroTimer.swift
//  Chronos
//

import Foundation


// MARK: PomodoroTimer

/// Publishes progress through repeating pomodoro intervals measured from a fixed start date.
///
/// Stopping display updates does not pause elapsed wall-clock time.
///
class PomodoroTimer: ObservableObject {

    // MARK: - Life cycle methods

    /// Creates a stopped timer with zero elapsed time and the supplied pomodoro duration.
    ///
    /// Use `startTimer()` to begin updates and catch up to elapsed time since `startDate`.
    /// Fractional seconds in `timeInterval` are truncated, and total minutes use integer division.
    ///
    /// - Parameters:
    ///     - startDate: The reference start date, defaulting to now.
    ///     - timeInterval: The duration of each repeating pomodoro, defaulting to 25 minutes.
    /// - Precondition: `timeInterval` must convert to a positive, representable `Int` number of seconds.
    ///   A zero total would cause division by zero when the timer updates.
    ///   Use a start date no later than the update time for nonnegative progress.
    ///
    init(startDate: Date = Date(), timeInterval: TimeInterval = TimeInterval(25 * 60)) {
        self.startDate = startDate
        totalSeconds = Int(timeInterval)
        totalMinutes = totalSeconds / 60
        secondsElapsed = 0
        secondsRemaining = totalSeconds
        minutesElapsed = 0
        minutesRemaining = totalMinutes
        progress = 0
    }

    // MARK: - Properties

    /// The total length of each pomodoro in minutes.
    ///
    let totalMinutes: Int

    /// The total length of each pomodoro in seconds.
    ///
    let totalSeconds: Int

    /// The starting Date of the first pomodoro.
    ///
    let startDate: Date

    /// The number of seconds in the current pomodoro that have already elapsed.
    ///
    @Published var secondsElapsed: Int

    /// The number of seconds in the current pomodoro that are still remaining.
    ///
    @Published var secondsRemaining: Int

    /// The elapsed fraction of the current pomodoro, from zero up to but not including one.
    ///
    /// Resets to zero at each interval boundary for a positive duration and nonfuture start date.
    ///
    @Published var progress: Double

    /// The number of minutes in the current pomodoro that have already elapsed.
    ///
    @Published var minutesElapsed: Int

    /// The total whole minutes minus elapsed whole minutes in the current pomodoro.
    ///
    /// This is not a conversion of `secondsRemaining` to whole minutes.
    ///
    @Published var minutesRemaining: Int

    private let frequency: TimeInterval = 1.0 / 60.0
    private var timer: Timer?
    private var timerStopped = true

    // MARK: - Methods

    /// Starts periodic updates on the current run loop unless they are already active.
    ///
    /// Requests updates at 60 Hz, computing whole seconds since `startDate` modulo `totalSeconds`.
    /// Restarting catches up to wall-clock time rather than resuming a paused countdown.
    ///
    func startTimer() {
        if timerStopped {
            timer = Timer.scheduledTimer(withTimeInterval: frequency, repeats: true) { [weak self] timer in
                if let self = self {
                    let secondsElapsed = Date().timeIntervalSince1970 - self.startDate.timeIntervalSince1970
                    self.update(secondsElapsed: Int(secondsElapsed) % self.totalSeconds)
                }
            }
            timerStopped = false
        }
    }

    /// Stop the Timer.
    ///
    /// Stops periodic updates without changing `startDate` or the last published values.
    /// Use this to avoid churn while the pomodoro is not visible;
    /// elapsed wall-clock time still counts when updates resume.
    ///
    func stopTimer() {
        timer?.invalidate()
        timer = nil
        timerStopped = true
    }

    private func update(secondsElapsed: Int) {
        self.secondsElapsed = secondsElapsed
        secondsRemaining = totalSeconds - secondsElapsed
        minutesElapsed = secondsElapsed / 60
        minutesRemaining = totalMinutes - minutesElapsed
        progress = totalSeconds > 0 ? Double(secondsElapsed)  / Double(totalSeconds) : 0
    }

}
