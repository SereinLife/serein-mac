import SwiftUI

struct SetupWizardView: View {
    @Environment(AppState.self) private var appState
    @State private var currentStep: SetupStep = .icloud

    enum SetupStep: Int, CaseIterable {
        case icloud = 0
        case transcription = 1
        case environment = 2
        case complete = 3

        var title: String {
            switch self {
            case .icloud: "iCloud Connection"
            case .transcription: "Transcription"
            case .environment: "Environment"
            case .complete: "Ready"
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Progress bar
            HStack(spacing: 4) {
                ForEach(SetupStep.allCases, id: \.rawValue) { step in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(step.rawValue <= currentStep.rawValue
                              ? Color.accentColor
                              : Color.secondary.opacity(0.2))
                        .frame(height: 4)
                }
            }
            .padding(.horizontal, 32)
            .padding(.top, 24)

            Spacer()

            // Step content
            Group {
                switch currentStep {
                case .icloud:
                    ICloudCheckView()
                case .transcription:
                    TranscriptionConfigView()
                case .environment:
                    EnvironmentCheckView()
                case .complete:
                    SetupCompleteView()
                }
            }
            .frame(maxWidth: 500)

            Spacer()

            // Navigation
            HStack {
                if currentStep.rawValue > 0 {
                    Button("Back") {
                        withAnimation {
                            currentStep = SetupStep(rawValue: currentStep.rawValue - 1) ?? .icloud
                        }
                    }
                }
                Spacer()
                if currentStep != .complete {
                    Button("Continue") {
                        withAnimation {
                            currentStep = SetupStep(rawValue: currentStep.rawValue + 1) ?? .complete
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(32)
        }
        .navigationTitle("Setup — \(currentStep.title)")
    }
}
