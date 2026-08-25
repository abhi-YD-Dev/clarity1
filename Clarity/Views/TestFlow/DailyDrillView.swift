
import SwiftUI

private struct DrillStep: Identifiable {
    let id: UUID
    let topic: Topic
}

/// Chains a sequence of TestWizardView sessions, one per topic, without modifying
/// TestWizardView's own internal flow. Each step is presented as its own `.sheet`,
/// which gives it its own local `@Environment(\.dismiss)` scope — so when a step
/// finishes and dismisses itself, it doesn't accidentally dismiss this whole drill.
struct DailyDrillView: View {
    @Environment(\.dismiss) private var dismiss
    let drillTopics: [Topic]

    @State private var currentStep: DrillStep?
    @State private var currentIndex = 0
    @State private var stepCompleted = false
    @State private var didFinishDrill = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if didFinishDrill {
                completionScreen
            } else {
                ProgressView().tint(.white)
            }
        }
        .sheet(item: $currentStep, onDismiss: handleStepDismissed) { step in
            TestWizardView(topic: step.topic, onComplete: { stepCompleted = true })
        }
        .onAppear {
            guard currentStep == nil, !didFinishDrill, !drillTopics.isEmpty else { return }
            currentStep = DrillStep(id: drillTopics[0].id, topic: drillTopics[0])
        }
    }

    private func handleStepDismissed() {
        guard stepCompleted else {
            // User backed out of a step rather than completing it — end the whole drill,
            // same as backing out of a normal single-topic test.
            dismiss()
            return
        }
        stepCompleted = false
        let nextIndex = currentIndex + 1
        if nextIndex < drillTopics.count {
            currentIndex = nextIndex
            currentStep = DrillStep(id: drillTopics[nextIndex].id, topic: drillTopics[nextIndex])
        } else {
            withAnimation { didFinishDrill = true }
        }
    }

    private var completionScreen: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)

            Text("Drill Complete")
                .font(.system(.title, weight: .heavy))
                .foregroundColor(.white)

            Text("You reviewed \(drillTopics.count) topic\(drillTopics.count == 1 ? "" : "s") today.")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.6))

            Button {
                dismiss()
            } label: {
                Text("Done")
                    .font(.system(.headline, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(Color.white)
                    .clipShape(Capsule())
            }
            .padding(.top, 8)
        }
        .padding()
    }
}
