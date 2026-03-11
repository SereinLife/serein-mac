import SwiftUI

struct PreferencesView: View {
    @State private var preferences = Preferences.shared

    var body: some View {
        TabView {
            Form {
                Section("Transcription") {
                    Picker("Method", selection: $preferences.transcriptionMethod) {
                        Text("None").tag("none")
                        Text("Whisper.cpp (Local)").tag("whisper")
                        Text("OpenAI API").tag("openai")
                    }

                    if preferences.transcriptionMethod == "whisper" {
                        LabeledContent("Model Path") {
                            Text(preferences.whisperModelPath.isEmpty ? "Not set" : preferences.whisperModelPath)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("Setup") {
                    Toggle("Show setup wizard on launch", isOn: .init(
                        get: { !preferences.hasCompletedSetup },
                        set: { preferences.hasCompletedSetup = !$0 }
                    ))
                }
            }
            .tabItem {
                Label("General", systemImage: "gearshape")
            }
            .frame(width: 450, height: 250)
        }
    }
}
