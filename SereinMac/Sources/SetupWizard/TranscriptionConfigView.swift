import SwiftUI

enum TranscriptionMethod: String, CaseIterable {
    case whisperLocal = "Whisper.cpp (Local)"
    case openAIAPI = "OpenAI API"
    case none = "Skip for now"
}

struct TranscriptionConfigView: View {
    @State private var selectedMethod: TranscriptionMethod = .none
    @State private var apiKey: String = ""
    @State private var whisperModelPath: String = ""

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "waveform")
                .font(.system(size: 48))
                .foregroundColor(.accentColor)

            Text("Transcription Method")
                .font(.title2)
                .fontWeight(.medium)

            Text("Choose how voice captures are transcribed into text.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Picker("Method", selection: $selectedMethod) {
                ForEach(TranscriptionMethod.allCases, id: \.self) { method in
                    Text(method.rawValue).tag(method)
                }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 400)

            switch selectedMethod {
            case .whisperLocal:
                VStack(alignment: .leading, spacing: 8) {
                    Text("Whisper Model Path")
                        .font(.callout)
                        .fontWeight(.medium)
                    HStack {
                        TextField("Path to .bin model file", text: $whisperModelPath)
                            .textFieldStyle(.roundedBorder)
                        Button("Browse...") {
                            let panel = NSOpenPanel()
                            panel.allowedContentTypes = [.data]
                            panel.canChooseFiles = true
                            panel.canChooseDirectories = false
                            if panel.runModal() == .OK {
                                whisperModelPath = panel.url?.path(percentEncoded: false) ?? ""
                            }
                        }
                    }
                    Text("Download models from huggingface.co/ggerganov/whisper.cpp")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: 400)

            case .openAIAPI:
                VStack(alignment: .leading, spacing: 8) {
                    Text("OpenAI API Key")
                        .font(.callout)
                        .fontWeight(.medium)
                    SecureField("sk-...", text: $apiKey)
                        .textFieldStyle(.roundedBorder)
                    Text("Stored securely in Keychain. Cost: ~$0.006/minute.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: 400)

            case .none:
                Text("You can configure transcription later in Settings.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(32)
    }
}
