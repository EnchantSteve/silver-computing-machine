import Foundation
import CoreFoundation

final class DarwinNotifier {
    static let shared = DarwinNotifier()

    private let center = CFNotificationCenterGetDarwinNotifyCenter()
    private var handlers: [String: [() -> Void]] = [:]
    private var registered = Set<String>()

    private let callback: CFNotificationCallback = { _, _, name, _, _ in
        guard let cfName = name else { return }
        let key = cfName.rawValue as String
        DispatchQueue.main.async {
            DarwinNotifier.shared.fire(key)
        }
    }

    private init() {}

    func observe(_ name: String, handler: @escaping () -> Void) {
        handlers[name, default: []].append(handler)
        guard !registered.contains(name) else { return }
        CFNotificationCenterAddObserver(
            center,
            nil,
            callback,
            name as CFString,
            nil,
            .deliverImmediately
        )
        registered.insert(name)
    }

    func post(_ name: String) {
        CFNotificationCenterPostNotification(
            center,
            CFNotificationName(name as CFString),
            nil,
            nil,
            true
        )
    }

    private func fire(_ name: String) {
        handlers[name]?.forEach { $0() }
    }
}
