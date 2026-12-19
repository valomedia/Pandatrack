//
//  NotificationCenter+addObserver.swift
//  Chronos
//

import Foundation


// MARK: NotificationCenter

extension NotificationCenter {

    // MARK: + addObserver

    /// Registers the same observer block once for each supplied notification name.
    ///
    /// Keep the returned tokens to remove the registrations when they are no longer needed.
    /// - Parameters:
    ///   - names: The notification names to observe, in registration order.
    ///   - obj: The sender to observe, or `nil` to accept notifications from any sender.
    ///   - queue: The delivery queue, or `nil` to run synchronously on the posting thread.
    ///   - block: The block invoked for each matching notification.
    /// - Returns: Observer tokens in the same order as `names`.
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
