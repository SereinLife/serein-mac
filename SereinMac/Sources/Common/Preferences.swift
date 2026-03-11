import Foundation

/// Persistent preferences for the Mac app.
@MainActor @Observable
final class Preferences {
    static let shared = Preferences()

    @ObservationIgnored
    private let defaults = UserDefaults.standard

    var transcriptionMethod: String {
        get { defaults.string(forKey: "transcriptionMethod") ?? "none" }
        set { defaults.set(newValue, forKey: "transcriptionMethod") }
    }

    var whisperModelPath: String {
        get { defaults.string(forKey: "whisperModelPath") ?? "" }
        set { defaults.set(newValue, forKey: "whisperModelPath") }
    }

    var hasCompletedSetup: Bool {
        get { defaults.bool(forKey: "hasCompletedSetup") }
        set { defaults.set(newValue, forKey: "hasCompletedSetup") }
    }
}
