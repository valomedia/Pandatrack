//
//  NotificationCenter+addObserver.swift
//  Chronos
//

import Foundation


// MARK: NotificationCenter

extension NotificationCenter {

    // MARK: + addObserver

    /// Adds entries to the notification center for multiple names.
    ///
    /// Calls `addObserver(forName:object:queue:using:)` once per name, without deduplicating names.
    /// Retain the returned tokens and remove each observer when it is no longer needed.
    ///
    /// - Parameters:
    ///     - names: The names of the notifications to register for delivery to the observer block.
    ///     - obj: The notification sender to match, or `nil` to accept any sender.
    ///     - queue: The delivery queue, or `nil` to run synchronously on the posting thread.
    ///     - block: The block that executes when receiving a notification.
    /// - Returns: Observer tokens in the same order as `names`, or an empty array for no names.
    ///
    @discardableResult
    func addObserver(
            forNames names: [NSNotification.Name],
            object obj: Any?,
            queue: OperationQueue?,
            using block: @escaping @Sendable (Notification) -> Void
    ) -> [NSObjectProtocol] {
        names.map { name in self.addObserver(forName: name, object: obj, queue: queue, using: block) }
    }

}
