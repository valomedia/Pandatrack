//
//  PomodoroTimer.swift
//  Chronos
//

import Foundation


// MARK: PomodoroTimer

/// Publishes progress through repeating Pomodoro intervals measured from a fixed start date.
class PomodoroTimer: ObservableObject {

    // MARK: - Life cycle methods

    /// Creates a stopped progress timer for repeating intervals of the specified length.
    ///
    /// Call `startTimer()` to begin refreshing progress from the original start date.
    /// - Parameters:
    ///   - startDate: The start of the first interval; defaults to now.
    ///   - timeInterval: Each interval's duration in seconds, truncated to whole seconds; defaults to 25 minutes.
    /// - Precondition: `timeInterval` must yield a positive integer number of seconds.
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

    /// The progress of the current pomodoro as a floating-point value between 0 and 1.
    ///
    @Published var progress: Double

    /// The number of minutes in the current pomodoro that have already elapsed.
    ///
    @Published var minutesElapsed: Int

    /// The number of minutes in the current pomodoro that are still remaining.
    ///
    @Published var minutesRemaining: Int

    private let frequency: TimeInterval = 1.0 / 60.0
    private var timer: Timer?
    private var timerStopped = true

    // MARK: - Methods

    /// Starts refreshing progress at a scheduled interval of 1/60 second unless already active.
    ///
    /// Progress is calculated from `startDate` and wraps after each Pomodoro interval.
    /// Restarting catches up to the current time rather than resuming paused progress.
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

    /// Stops refreshing published progress without pausing the underlying Pomodoro intervals.
    ///
    /// Use this to avoid updates while the timer is not visible.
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
