import Foundation

final class SharedStore {
    static let shared = SharedStore()

    static let ocrTextUpdated = "com.islandanswer.261206a1.ocrUpdated"
    static let answerReady = "com.islandanswer.261206a1.answerReady"

    private enum Key {
        static let settings = "settings"
        static let recognizedText = "recognizedText"
        static let answer = "answer"
        static let updatedAt = "updatedAt"
    }

    private let defaults: UserDefaults

    private init() {
        defaults = UserDefaults(suiteName: AppGroup.identifier) ?? .standard
    }

    var settings: CaptureSettings {
        get {
            guard let data = defaults.data(forKey: Key.settings),
                  let value = try? JSONDecoder().decode(CaptureSettings.self, from: data)
            else { return .default }
            return value
        }
        set {
            guard let data = try? JSONEncoder().encode(newValue) else { return }
            defaults.set(data, forKey: Key.settings)
        }
    }

    var recognizedText: String {
        get { defaults.string(forKey: Key.recognizedText) ?? "" }
        set {
            defaults.set(newValue, forKey: Key.recognizedText)
            DarwinNotifier.shared.post(Self.ocrTextUpdated)
        }
    }

    var answer: String {
        get { defaults.string(forKey: Key.answer) ?? "" }
        set {
            defaults.set(newValue, forKey: Key.answer)
            defaults.set(Date(), forKey: Key.updatedAt)
            DarwinNotifier.shared.post(Self.answerReady)
        }
    }

    var updatedAt: Date {
        defaults.object(forKey: Key.updatedAt) as? Date ?? .distantPast
    }
}
