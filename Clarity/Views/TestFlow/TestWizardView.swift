
import SwiftUI
import SwiftData
import PhotosUI
import FoundationModels
import AVFoundation


struct TestWizardView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss)      private var dismiss

    let topic: Topic
    /// Fired right before this attempt is saved and the view dismisses itself.
    /// Optional and defaults to nil — every existing `TestWizardView(topic:)` call
    /// site is unaffected. Used by DailyDrillView to chain multiple topics in a row.
    var onComplete: (() -> Void)? = nil

    enum TestStep: Int, CaseIterable {
        case question = 0, confidence, answer, evaluationChoice,
             compareAnswers, predictScore, aiReveal, reflection
    }

    enum EvaluationMode { case none, selfReflect, aiOnly, ultimateCalibration }

    @State private var step: TestStep = .question
    @State private var evalMode: EvaluationMode = .none
    @State private var slideForward = true

    @State private var showHint      = false
    @State private var confidence    = 50.0
    @State private var userAnswers:  [SolutionMedia] = []
    @State private var predictedScore = 50.0
    @State private var aiScore:      Int? = nil
    @State private var reflectionText = ""
    @State private var isAnalyzing   = false

    @State private var streamingState:    StreamingState = .idle
    @State private var partialResult:     AIAnalysisResult.PartiallyGenerated? = nil
    @State private var finalResult:       AIAnalysisResult? = nil
    @State private var evaluationProfile: EvaluationProfile? = nil
    
    @State private var showingTextAdd          = false
    @State private var pendingTextAnswer       = ""
    @State private var showingImageActionSheet = false
    @State private var showingCamera           = false
    @State private var showingGallery          = false
    @State private var cameraImageData: Data?  = nil
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @StateObject private var voiceRecorder     = VoiceRecorder()
    @State private var speechSynthesizer       = AVSpeechSynthesizer()
    @State private var isSpeaking              = false


    private var stepAccent: Color {
        Color(red: 0.35, green: 0.40, blue: 0.82)
    }

    private var stepLabel: String {
        switch step {
        case .question:         return "Question"
        case .confidence:       return "Confidence"
        case .answer:           return "Your Answer"
        case .evaluationChoice: return "Evaluate"
        case .compareAnswers:   return "Compare"
        case .predictScore:     return "Self Grade"
        case .aiReveal:         return "AI Result"
        case .reflection:       return "Reflect"
        }
    }

    private var stepNumber: Int { step.rawValue + 1 }
    private var totalSteps: Int { TestStep.allCases.count }

    var isButtonDisabled: Bool {
        if step == .evaluationChoice && evalMode == .none { return true }
        if step == .answer && userAnswers.isEmpty { return true }
        if step == .aiReveal {
            switch streamingState {
            case .preparing, .toolCalling, .streaming: return true
            default: return false
            }
        }
        return false
    }

    private var primaryLabel: String {
        switch step {
        case .question:         return "I'm Ready"
        case .confidence:       return "Begin Recall"
        case .answer:           return "Lock In Answer"
        case .evaluationChoice: return "Continue"
        case .compareAnswers:   return "Grade Myself"
        case .predictScore:     return evalMode == .selfReflect ? "Confirm Grade" : "Reveal AI Reality"
        case .aiReveal:         return isAnalyzing ? "Analyzing…" : "Continue to Reflection"
        case .reflection:       return "Save Attempt"
        }
    }

    private var gradeScoreColor: Color {
        let val = evalMode == .selfReflect ? Int(predictedScore) : (aiScore ?? 0)
        switch val {
        case 80...100: return Color(red: 0.3, green: 0.85, blue: 0.5)
        case 60...79:  return Color(red: 0.35, green: 0.65, blue: 0.95)
        case 40...59:  return Color(red: 1.0, green: 0.8, blue: 0.2)
        default:       return Color(red: 0.95, green: 0.4, blue: 0.4)
        }
    }

    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.08).ignoresSafeArea()

            // Ambient background glow keyed to step accent
            RadialGradient(
                colors: [stepAccent.opacity(0.12), .clear],
                center: .top,
                startRadius: 20,
                endRadius: 380
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.5), value: step)

            Text("\(stepNumber)")
                .font(.system(size: 240, weight: .black, design: .rounded))
                .foregroundColor(stepAccent.opacity(0.04))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .offset(x: 30, y: 40)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.4), value: step)

            VStack(spacing: 0) {

                navBar

                stepHeader
                    .padding(.horizontal, 28)
                    .padding(.top, 8)
                    .padding(.bottom, 24)

                ScrollView(showsIndicators: false) {
                    ZStack {
                        currentStepView
                            .id(step)
                            .transition(
                                .asymmetric(
                                    insertion: .move(edge: slideForward ? .trailing : .leading).combined(with: .opacity),
                                    removal:   .move(edge: slideForward ? .leading  : .trailing).combined(with: .opacity)
                                )
                            )
                    }
                    .animation(.spring(response: 0.42, dampingFraction: 0.85), value: step)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 140)
                }

                Spacer(minLength: 0)
            }
            VStack {
                Spacer()
                primaryButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                    .background(
                        LinearGradient(
                            colors: [.clear, Color(red: 0.05, green: 0.05, blue: 0.08)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 120)
                        .ignoresSafeArea()
                    )
            }
        }
        .navigationTitle("")
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .sensoryFeedback(.selection, trigger: step)
        .sensoryFeedback(.selection, trigger: showHint)
        .sheet(isPresented: $showingTextAdd) {
            TextInputSheet(
                isPresented: $showingTextAdd,
                text: $pendingTextAnswer,
                onAdd: { newText in
                    userAnswers.append(SolutionMedia(type: .text, textContent: newText))
                },
                accentColor: stepAccent
            )
        }
        .sheet(isPresented: $showingImageActionSheet) {
            ImageSourceSheet(
                isPresented: $showingImageActionSheet,
                onTakePhoto: { showingCamera = true },
                onChooseGallery: { showingGallery = true },
                accentColor: stepAccent
            )
        }
        .photosPicker(isPresented: $showingGallery, selection: $selectedPhotoItem, matching: .images, photoLibrary: .shared())
        .sheet(isPresented: $showingCamera) {
            CameraPicker(selectedImageData: $cameraImageData).ignoresSafeArea()
        }
        .onChange(of: cameraImageData) { _, newData in
            if let data = newData { userAnswers.append(SolutionMedia(type: .image, imageData: data)); cameraImageData = nil }
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    userAnswers.append(SolutionMedia(type: .image, imageData: data))
                }
                selectedPhotoItem = nil
            }
        }
    }
    private var navBar: some View {
        HStack {
            Button {
                if isSpeaking {
                    speechSynthesizer.stopSpeaking(at: .immediate)
                    isSpeaking = false
                }
                if step.rawValue > 0 {
                    slideForward = false
                    withAnimation { step = TestStep(rawValue: step.rawValue - 1)! }
                } else {
                    dismiss()
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundColor(.white.opacity(0.85))
                    .frame(width: 38, height: 38)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            Spacer()

            VStack(spacing: 6) {
                HStack(spacing: 5) {
                    ForEach(0..<totalSteps, id: \.self) { i in
                        Capsule()
                            .fill(i <= step.rawValue ? stepAccent : Color.white.opacity(0.15))
                            .frame(width: i == step.rawValue ? 18 : 5, height: 5)
                            .shadow(color: i == step.rawValue ? stepAccent.opacity(0.8) : .clear, radius: 4)
                            .animation(.spring(response: 0.35), value: step)
                    }
                }

                Text("\(stepNumber) of \(totalSteps)")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.45))
            }

            Spacer()

            HStack(spacing: 4) {
                Image(systemName: topic.difficulty == .easy ? "gauge.with.dots.needle.33percent" : (topic.difficulty == .medium ? "gauge.with.dots.needle.67percent" : "flame.fill"))
                    .font(.caption2.weight(.bold))
                Text(topic.difficultyRaw.uppercased())
                    .font(.caption2.weight(.bold))
                    .kerning(0.5)
            }
            .foregroundColor(topic.difficulty.color)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(topic.difficulty.color.opacity(0.12))
            .clipShape(Capsule())
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 4)
    }

    private var stepHeader: some View {
        HStack(alignment: .bottom) {
            Text(stepLabel)
                .font(.largeTitle.weight(.bold))
                .foregroundColor(.white)

            Spacer()
        }
    }

    @ViewBuilder
    private var currentStepView: some View {
        switch step {
        case .question:         questionStep
        case .confidence:       confidenceStep
        case .answer:           answerStep
        case .evaluationChoice: evaluationChoiceStep
        case .compareAnswers:   compareAnswersStep
        case .predictScore:     predictScoreStep
        case .aiReveal:         aiRevealStep
        case .reflection:       reflectionStep
        }
    }

    private var questionStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 20) {
                // Header: Topic badge + Listen Aloud button
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "doc.text.fill")
                            .font(.caption2.weight(.bold))
                        Text(topic.title)
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                    }
                    .foregroundColor(stepAccent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(stepAccent.opacity(0.12))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(stepAccent.opacity(0.25), lineWidth: 1)
                    )

                    Spacer()

                    Button {
                        speakQuestion()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: isSpeaking ? "speaker.wave.3.fill" : "speaker.wave.2")
                                .font(.caption.weight(.semibold))
                                .symbolEffect(.variableColor.iterative, isActive: isSpeaking)
                            Text(isSpeaking ? "Stop" : "Listen")
                                .font(.caption2.weight(.bold))
                        }
                        .foregroundColor(isSpeaking ? stepAccent : .white.opacity(0.75))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.white.opacity(0.07))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                Text(topic.question)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)

                Divider()
                    .overlay(Color.white.opacity(0.08))
                    .padding(.vertical, 4)

                VStack(alignment: .leading, spacing: 12) {
                    Button {
                        withAnimation(.spring(response: 0.35)) { showHint.toggle() }
                        HapticManager.shared.selection()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: showHint ? "lightbulb.fill" : "lightbulb")
                                .font(.subheadline.weight(.semibold))
                                .symbolEffect(.bounce, value: showHint)
                            Text(showHint ? "Hide Hint" : "Show Hint")
                                .font(.subheadline.weight(.semibold))
                        }
                        .foregroundColor(Color(red: 1.0, green: 0.8, blue: 0.2))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Color(red: 1.0, green: 0.8, blue: 0.2).opacity(0.1))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color(red: 1.0, green: 0.8, blue: 0.2).opacity(0.25), lineWidth: 1))
                    }
                    .buttonStyle(.plain)

                    if showHint {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "lightbulb.fill")
                                .font(.subheadline)
                                .foregroundColor(Color(red: 1.0, green: 0.8, blue: 0.2))
                                .padding(.top, 2)
                            Text(topic.quickHint)
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.white.opacity(0.9))
                                .lineSpacing(4)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(red: 1.0, green: 0.8, blue: 0.2).opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color(red: 1.0, green: 0.8, blue: 0.2).opacity(0.2), lineWidth: 1))
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
            }
            .stepCard(accent: stepAccent)

            // Answer Mode Preview Chips (Option 1)
            answerModePreviewSection
        }
    }

    private var answerModePreviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(stepAccent)
                Text("WAYS YOU CAN ANSWER")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.white.opacity(0.5))
                    .kerning(0.6)
            }
            .padding(.horizontal, 4)

            HStack(spacing: 8) {
                answerModePill(icon: "mic.fill", label: "Voice", sublabel: "Speak it")
                answerModePill(icon: "text.alignleft", label: "Typed", sublabel: "Write it")
                answerModePill(icon: "doc.viewfinder", label: "Scan", sublabel: "Draw notes")
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(white: 0.12, opacity: 0.5),
                            Color(white: 0.08, opacity: 0.5)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [stepAccent.opacity(0.25), Color.white.opacity(0.06)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }

    private func answerModePill(icon: String, label: String, sublabel: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.footnote.weight(.semibold))
                .foregroundColor(stepAccent)
                .frame(width: 28, height: 28)
                .background(stepAccent.opacity(0.12))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.caption.weight(.bold))
                    .foregroundColor(.white)
                Text(sublabel)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(.white.opacity(0.45))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
        )
    }

    private func speakQuestion() {
        if isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
            isSpeaking = false
        } else {
            let utterance = AVSpeechUtterance(string: topic.question)
            utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
            utterance.rate = 0.5
            speechSynthesizer.speak(utterance)
            isSpeaking = true
        }
    }

    private var confidenceStep: some View {
        VStack(alignment: .leading, spacing: 32) {

            VStack(alignment: .leading, spacing: 8) {
                Text("Before writing a single word")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.6))
                Text("How confident are you that you know this?")
                    .font(.title3.weight(.bold))
                    .foregroundColor(.white)
                    .lineSpacing(4)
            }

            VStack(spacing: 4) {
                Text("\(Int(confidence))")
                    .font(.system(size: 88, weight: .black, design: .rounded))
                    .foregroundColor(stepAccent)
                    .shadow(color: stepAccent.opacity(0.5), radius: 24)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.25), value: Int(confidence))

                Text("percent confident")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.white.opacity(0.45))
            }
            .frame(maxWidth: .infinity)

            VStack(spacing: 12) {
                Slider(value: $confidence, in: 0...100, step: 5)
                    .tint(stepAccent)
                    .onChange(of: confidence) { HapticManager.shared.selection() }

                HStack {
                    Text("Not sure at all")
                    Spacer()
                    Text("Completely certain")
                }
                .font(.caption2.weight(.semibold))
                .foregroundColor(.white.opacity(0.4))
            }

            confidenceBandLabel
        }
        .stepCard(accent: stepAccent)
    }

    private var confidenceBandLabel: some View {
        let conf = Int(confidence)
        let (label, color): (String, Color) = {
            switch conf {
            case 0..<30:   return ("Low confidence · Be honest with yourself", .orange)
            case 30..<60:  return ("Moderate confidence · Interesting territory", Color(red: 1.0, green: 0.8, blue: 0.2))
            case 60..<85:  return ("High confidence · Let's see if it holds up", Color(red: 0.3, green: 0.85, blue: 0.5))
            default:       return ("Very high confidence · Bold claim!", Color(red: 0.2, green: 0.9, blue: 0.45))
            }
        }()

        return HStack(spacing: 8) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundColor(color.opacity(0.95))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(color.opacity(0.12))
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(color.opacity(0.25), lineWidth: 0.8)
        )
        .animation(.easeInOut(duration: 0.2), value: Int(confidence / 30))
    }

    private var answerStep: some View {
        VStack(alignment: .leading, spacing: 24) {

            VStack(alignment: .leading, spacing: 8) {
                Text("No hints. No peeking.")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.6))
                Text("Write everything you know from memory.")
                    .font(.title3.weight(.bold))
                    .foregroundColor(.white)
                    .lineSpacing(4)
            }

            if !userAnswers.isEmpty {
                VStack(spacing: 10) {
                    ForEach(userAnswers) { answer in
                        answerChip(answer)
                    }
                }
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "square.and.pencil")
                        .font(.title2.weight(.medium))
                        .foregroundColor(stepAccent.opacity(0.6))
                    Text("Add text, snap notes, or speak your answer")
                        .font(.caption.weight(.medium))
                        .foregroundColor(.white.opacity(0.5))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
                .background(Color.white.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
            }

            HStack(spacing: 10) {
                inputModeButton(icon: "text.alignleft", label: "Text", color: stepAccent) {
                    showingTextAdd = true
                    HapticManager.shared.selection()
                }
                inputModeButton(icon: "camera.viewfinder", label: "Image", color: stepAccent) {
                    showingImageActionSheet = true
                    HapticManager.shared.selection()
                }

                Button {
                    if voiceRecorder.isRecording {
                        if let data = voiceRecorder.stopRecording() {
                            userAnswers.append(SolutionMedia(type: .voice, audioData: data))
                        }
                        HapticManager.shared.impact(style: .rigid)
                    } else {
                        voiceRecorder.startRecording()
                        HapticManager.shared.impact(style: .medium)
                    }
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: voiceRecorder.isRecording ? "stop.circle.fill" : "mic.fill")
                            .font(.title3.weight(.semibold))
                            .symbolEffect(.pulse, isActive: voiceRecorder.isRecording)
                        Text(voiceRecorder.isRecording ? "Stop" : "Voice")
                            .font(.caption.weight(.bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        Group {
                            if voiceRecorder.isRecording {
                                Color.red
                            } else {
                                LinearGradient(
                                    colors: [stepAccent.opacity(0.2), stepAccent.opacity(0.1)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            }
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(voiceRecorder.isRecording ? Color.red.opacity(0.6) : stepAccent.opacity(0.3), lineWidth: 1)
                    )
                    .scaleEffect(voiceRecorder.isRecording ? 1.03 : 1.0)
                    .animation(.spring(response: 0.3), value: voiceRecorder.isRecording)
                }
                .buttonStyle(.plain)
            }
        }
        .stepCard(accent: stepAccent)
    }

    private func answerChip(_ answer: SolutionMedia) -> some View {
        HStack(spacing: 12) {
            Image(systemName: answer.type == .text ? "text.alignleft" : answer.type == .image ? "photo" : "waveform")
                .font(.footnote.weight(.semibold))
                .foregroundColor(stepAccent)
                .frame(width: 32, height: 32)
                .background(stepAccent.opacity(0.15))
                .clipShape(Circle())

            Group {
                if answer.type == .text {
                    Text(answer.textContent ?? "")
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .lineLimit(2)
                } else if answer.type == .image, let data = answer.imageData, let img = UIImage(data: data) {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 34)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else if answer.type == .voice {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Voice Recording")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.white)
                        Text("Audio attached")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
            }

            Spacer()

            Button {
                withAnimation(.spring()) { userAnswers.removeAll { $0.id == answer.id } }
                HapticManager.shared.selection()
            } label: {
                Image(systemName: "xmark")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.white.opacity(0.6))
                    .frame(width: 26, height: 26)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(stepAccent.opacity(0.25), lineWidth: 1)
        )
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    private func inputModeButton(icon: String, label: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.title3.weight(.semibold))
                Text(label).font(.caption.weight(.bold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                LinearGradient(
                    colors: [color.opacity(0.2), color.opacity(0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(color.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var evaluationChoiceStep: some View {
        VStack(alignment: .leading, spacing: 20) {

            VStack(alignment: .leading, spacing: 8) {
                Text("Answer locked")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.6))
                Text("How do you want to evaluate?")
                    .font(.title3.weight(.bold))
                    .foregroundColor(.white)
            }

            VStack(spacing: 12) {
                evalOption(
                    title:    "Self Analysis",
                    subtitle: "Compare to model answer. Grade yourself.",
                    icon:     "person.fill.viewfinder",
                    color:    stepAccent,
                    selected: evalMode == .selfReflect
                ) {
                    evalMode = .selfReflect
                    HapticManager.shared.selection()
                }

                evalOption(
                    title:    "AI Analysis",
                    subtitle: "Instant objective grading by Apple Intelligence.",
                    icon:     "sparkles",
                    color:    stepAccent,
                    selected: evalMode == .aiOnly
                ) {
                    evalMode = .aiOnly
                    HapticManager.shared.selection()
                }

                evalOption(
                    title:    "Ultimate Calibration",
                    subtitle: "Predict your score first, then face the AI reality.",
                    icon:     "cpu.fill",
                    color:    stepAccent,
                    selected: evalMode == .ultimateCalibration
                ) {
                    evalMode = .ultimateCalibration
                    HapticManager.shared.selection()
                }
            }
        }
        .stepCard(accent: stepAccent)
    }

    private func evalOption(
        title: String, subtitle: String, icon: String,
        color: Color, selected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(color.opacity(selected ? 0.22 : 0.1))
                        .frame(width: 46, height: 46)
                    Image(systemName: icon)
                        .font(.title3.weight(.semibold))
                        .foregroundColor(selected ? color : .white.opacity(0.85))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline.weight(.bold))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.caption.weight(.medium))
                        .foregroundColor(.white.opacity(0.6))
                        .lineLimit(2)
                }

                Spacer()

                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title3.weight(.semibold))
                    .foregroundColor(selected ? color : .white.opacity(0.2))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        selected ?
                        LinearGradient(colors: [color.opacity(0.16), color.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        : LinearGradient(colors: [Color.white.opacity(0.04), Color.white.opacity(0.02)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(selected ? color.opacity(0.55) : Color.white.opacity(0.08), lineWidth: selected ? 1.5 : 1)
            )
            .shadow(color: selected ? color.opacity(0.25) : .clear, radius: 10, x: 0, y: 4)
            .animation(.spring(response: 0.3), value: selected)
        }
        .buttonStyle(.plain)
    }

    private var compareAnswersStep: some View {
        VStack(alignment: .leading, spacing: 20) {

            VStack(alignment: .leading, spacing: 8) {
                Text("No more guessing")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.6))
                Text("See the model answer.")
                    .font(.title3.weight(.bold))
                    .foregroundColor(.white)
            }

            comparePanel(
                title: "Model Answer",
                icon: "checkmark.seal.fill",
                color: Color(red: 0.3, green: 0.85, blue: 0.5),
                items: topic.solutions,
                emptyMessage: "No model solution provided."
            )

            comparePanel(
                title: "Your Answer",
                icon: "person.fill",
                color: stepAccent,
                items: userAnswers,
                emptyMessage: "No answer recorded."
            )
        }
        .stepCard(accent: stepAccent)
    }

    private func comparePanel(title: String, icon: String, color: Color, items: [SolutionMedia], emptyMessage: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(color)
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundColor(color)
                    .textCase(.uppercase)
                    .kerning(0.5)
            }

            if items.isEmpty {
                Text(emptyMessage)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.white.opacity(0.4))
                    .padding(.vertical, 8)
            } else {
                VStack(spacing: 8) {
                    ForEach(items) { item in renderMediaItem(item) }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func renderMediaItem(_ media: SolutionMedia) -> some View {
        if media.type == .text {
            Text(media.textContent ?? "")
                .font(.subheadline)
                .foregroundColor(.white)
                .lineSpacing(4)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        } else if media.type == .image, let data = media.imageData, let img = UIImage(data: data) {
            Image(uiImage: img)
                .resizable().scaledToFit()
                .frame(maxHeight: 180)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        } else if media.type == .voice, let data = media.audioData {
            AudioPlaybackRow(audioData: data)
        }
    }


    private var predictScoreStep: some View {
        VStack(alignment: .leading, spacing: 32) {

            VStack(alignment: .leading, spacing: 8) {
                Text(evalMode == .ultimateCalibration ? "Commit to a number" : "Be honest with yourself")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.6))
                Text(evalMode == .ultimateCalibration
                     ? "What score do you think you earned?"
                     : "What is your honest self-grade?")
                    .font(.title3.weight(.bold))
                    .foregroundColor(.white)
                    .lineSpacing(4)
            }

            VStack(spacing: 4) {
                Text("\(Int(predictedScore))")
                    .font(.system(size: 88, weight: .black, design: .rounded))
                    .foregroundColor(stepAccent)
                    .shadow(color: stepAccent.opacity(0.5), radius: 24)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.25), value: Int(predictedScore))

                Text("out of 100")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.white.opacity(0.45))
            }
            .frame(maxWidth: .infinity)

            VStack(spacing: 12) {
                Slider(value: $predictedScore, in: 0...100, step: 5)
                    .tint(stepAccent)
                    .onChange(of: predictedScore) { HapticManager.shared.selection() }
                HStack {
                    Text("0%")
                    Spacer()
                    Text("100%")
                }
                .font(.caption2.weight(.semibold))
                .foregroundColor(.white.opacity(0.4))
            }

            if evalMode == .ultimateCalibration {
                let gap = Int(confidence) - Int(predictedScore)
                HStack(spacing: 10) {
                    Image(systemName: "arrow.up.left.and.down.right.magnifyingglass")
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.7))
                    Text("Confidence: \(Int(confidence))%  →  Prediction: \(Int(predictedScore))%  =  \(gap > 0 ? "+" : "")\(gap) gap")
                        .font(.caption.weight(.semibold).monospaced())
                        .foregroundColor(.white.opacity(0.85))
                }
                .padding(12)
                .background(Color.white.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
            }
        }
        .stepCard(accent: stepAccent)
    }

  

    var aiRevealStep: some View {
        StreamingAIRevealView(
            streamingState: streamingState,
            partial: partialResult,
            finalResult: finalResult,
            profile: evaluationProfile,
            predictedScore: Int(predictedScore),
            confidence: Int(confidence),
            showPredicted: evalMode != .aiOnly
        )
    }

    private var reflectionStep: some View {
        VStack(alignment: .leading, spacing: 24) {

            VStack(alignment: .leading, spacing: 8) {
                Text("The session is over")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.6))
                Text("What did this reveal about you?")
                    .font(.title3.weight(.bold))
                    .foregroundColor(.white)
                    .lineSpacing(4)
            }

            HStack(spacing: 0) {
                scoreColumn(
                    label: "Confidence",
                    value: "\(Int(confidence))%",
                    color: Color(red: 0.35, green: 0.40, blue: 0.82),
                    icon: "brain"
                )
                VStack(spacing: 6) {
                    Image(systemName: "arrow.right")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.white.opacity(0.4))

                    let gap = Int(confidence) - (evalMode == .selfReflect ? Int(predictedScore) : (aiScore ?? 0))
                    Text("\(gap > 0 ? "+" : "")\(gap)")
                        .font(.caption2.weight(.heavy).monospaced())
                        .foregroundColor(gap == 0 ? .green : (abs(gap) > 20 ? .red : .orange))
                }
                .frame(maxWidth: .infinity)

                scoreColumn(
                    label: evalMode == .selfReflect ? "Self Grade" : "AI Grade",
                    value: "\(evalMode == .selfReflect ? Int(predictedScore) : (aiScore ?? 0))%",
                    color: gradeScoreColor,
                    icon: evalMode == .selfReflect ? "person.fill" : "sparkles"
                )
            }
            .padding(18)
            .background(Color.white.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 1))

            Text("Why did this gap happen? What do you think?")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.white.opacity(0.85))

            
            ZStack(alignment: .topLeading) {
                if reflectionText.isEmpty {
                    Text("Write your reflection here…")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.35))
                        .padding(14)
                }
                TextEditor(text: $reflectionText)
                    .font(.body)
                    .foregroundColor(.white)
                    .scrollContentBackground(.hidden)
                    .tint(stepAccent)
                    .frame(height: 130)
                    .padding(8)
            }
            .background(Color.white.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(stepAccent.opacity(reflectionText.isEmpty ? 0.15 : 0.4), lineWidth: 1))
            .animation(.easeInOut(duration: 0.2), value: reflectionText.isEmpty)
        }
        .stepCard(accent: stepAccent)
    }

    private func scoreColumn(label: String, value: String, color: Color, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(color.opacity(0.9))
            Text(value)
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundColor(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Primary Button

    private var primaryButton: some View {
        Button {
            if isSpeaking {
                speechSynthesizer.stopSpeaking(at: .immediate)
                isSpeaking = false
            }
            handlePrimaryAction()
            HapticManager.shared.impact(style: .rigid)
        } label: {
            HStack(spacing: 10) {
                if step == .aiReveal && isAnalyzing {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                        .scaleEffect(0.85)
                }
                Text(primaryLabel)
                    .font(.headline.weight(.bold))
                if !isButtonDisabled && step != .reflection {
                    Image(systemName: step == .reflection ? "checkmark" : "arrow.right")
                        .font(.footnote.weight(.bold))
                }
            }
            .foregroundColor(isButtonDisabled ? .white.opacity(0.25) : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                Group {
                    if isButtonDisabled {
                        AnyView(Color.white.opacity(0.07))
                    } else if step == .reflection {
                        AnyView(LinearGradient(
                            colors: [stepAccent, stepAccent.opacity(0.7)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                    } else {
                        AnyView(LinearGradient(
                            colors: [stepAccent, stepAccent.opacity(0.65)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(
                color: isButtonDisabled ? .clear : stepAccent.opacity(0.45),
                radius: 16, x: 0, y: 6
            )
            .animation(.spring(response: 0.35), value: isButtonDisabled)
        }
        .disabled(isButtonDisabled)
        .buttonStyle(.plain)
    }

    func handlePrimaryAction() {
        if step == .aiReveal && isAnalyzing { return }
        slideForward = true
        withAnimation {
            switch step {
            case .question, .confidence, .answer:
                advanceStep()
            case .evaluationChoice:
                if evalMode == .selfReflect {
                    step = .compareAnswers
                } else if evalMode == .aiOnly {
                    step = .aiReveal
                    triggerAIEvaluation()
                } else {
                    
                    step = .compareAnswers
                }
            case .compareAnswers:
                step = .predictScore
            case .predictScore:
                if evalMode == .ultimateCalibration {
                    step = .aiReveal
                    triggerAIEvaluation()
                } else {
                    step = .reflection
                }
            case .aiReveal:
                advanceStep()
            case .reflection:
                saveAttempt()
            }
        }
    }

    func advanceStep() {
        if let next = TestStep(rawValue: step.rawValue + 1) { step = next }
    }

    func triggerAIEvaluation() {
            switch streamingState {
            case .preparing, .toolCalling, .streaming: return
            default: break
            }
            partialResult = nil; finalResult = nil; evaluationProfile = nil
            isAnalyzing = true; streamingState = .idle

            // MINIMAL FIX: Extract thread-safe properties BEFORE entering the Task
            let payload = AIEvaluationPayload(
                title: topic.title,
                question: topic.question,
                quickHint: topic.quickHint,
                difficulty: topic.difficultyRaw,
                solutions: topic.solutions,
                userAnswers: userAnswers
            )

            if #available(iOS 26.0, *) {
                Task {
                    
                    await AIEvaluationEngine.shared.streamEvaluation(
                        payload: payload,
                        onStateChange: { s in
                            await MainActor.run { withAnimation(.spring(response: 0.4)) { self.streamingState = s } }
                        },
                        onProfileUpdate: { p in
                            await MainActor.run { self.evaluationProfile = p }
                        },
                        onPartialUpdate: { partial in
                            await MainActor.run {
                                withAnimation(.easeIn(duration: 0.15)) {
                                    self.partialResult = partial
                                    if let score = partial.accuracyScore { self.aiScore = score }
                                }
                            }
                        },
                        onComplete: { result in
                            await MainActor.run {
                                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                    self.finalResult = result
                                    self.aiScore = result.accuracyScore
                                    self.isAnalyzing = false
                                    HapticManager.shared.impact(style: .heavy)
                                }
                            }
                        },
                        onError: { error in
                            await MainActor.run {
                                withAnimation { self.streamingState = .failed(error.localizedDescription); self.isAnalyzing = false }
                            }
                            // Pass 'payload' to fallback
                            let fallback = await AIEvaluationEngine.shared.fallbackEvaluation(payload: payload)
                            await MainActor.run {
                                withAnimation { self.finalResult = fallback; self.aiScore = fallback.accuracyScore; self.streamingState = .complete; self.isAnalyzing = false }
                            }
                        }
                    )
                }
            } else {
                Task {
                    await MainActor.run { self.streamingState = .toolCalling }
                    
                    let fallback = await AIEvaluationEngine.shared.fallbackEvaluation(payload: payload)
                    await MainActor.run {
                        withAnimation(.spring()) {
                            self.finalResult = fallback; self.aiScore = fallback.accuracyScore
                            self.streamingState = .complete; self.isAnalyzing = false
                            HapticManager.shared.impact(style: .heavy)
                        }
                    }
                }
            }
        }
    func saveAttempt() {
        let textStrings = userAnswers.filter { $0.type == .text }.compactMap { $0.textContent }
        let attempt = Attempt(
            topicID: topic.id,
            confidenceLevel: Int(confidence),
            predictedScore: Int(predictedScore),
            aiScore: (evalMode == .aiOnly || evalMode == .ultimateCalibration) ? aiScore : nil,
            reflectionText: reflectionText,
            textAnswers: textStrings
        )
        modelContext.insert(attempt)
        onComplete?()
        dismiss()
    }
}


private struct StepCardModifier: ViewModifier {
    let accent: Color

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(white: 0.12, opacity: 0.7),
                                Color(white: 0.08, opacity: 0.7)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [accent.opacity(0.35), Color.white.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.35), radius: 18, x: 0, y: 8)
    }
}

extension View {
    fileprivate func stepCard(accent: Color) -> some View {
        modifier(StepCardModifier(accent: accent))
    }
}
struct AIEvaluationPayload: Sendable {
    let title: String
    let question: String
    let quickHint: String
    let difficulty: String
    let solutions: [SolutionMedia]
    let userAnswers: [SolutionMedia]
}

// MARK: - Text Input Sheet (Multi-line & spacious)

struct TextInputSheet: View {
    @Binding var isPresented: Bool
    @Binding var text: String
    let onAdd: (String) -> Void
    let accentColor: Color

    @FocusState private var isFocused: Bool

    private var isValid: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.07, green: 0.07, blue: 0.11).ignoresSafeArea()

                VStack(spacing: 16) {
                    ZStack(alignment: .topLeading) {
                        if text.isEmpty {
                            Text("Type your full explanation, key definitions, or code here…")
                                .font(.body)
                                .foregroundColor(.white.opacity(0.35))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 16)
                        }

                        TextEditor(text: $text)
                            .font(.body)
                            .foregroundColor(.white)
                            .scrollContentBackground(.hidden)
                            .padding(12)
                            .focused($isFocused)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.white.opacity(0.04))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(isFocused ? accentColor.opacity(0.5) : Color.white.opacity(0.08), lineWidth: 1)
                    )

                    // Bottom Primary Button for easy one-tap submission
                    Button {
                        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty {
                            onAdd(trimmed)
                            text = ""
                            isPresented = false
                            HapticManager.shared.impact(style: .medium)
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Text("Add to Answer")
                                .font(.headline.weight(.bold))
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.title3.weight(.bold))
                        }
                        .foregroundColor(isValid ? .white : .white.opacity(0.3))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Group {
                                if isValid {
                                    LinearGradient(
                                        colors: [accentColor, accentColor.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                } else {
                                    Color.white.opacity(0.07)
                                }
                            }
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: isValid ? accentColor.opacity(0.4) : .clear, radius: 12, x: 0, y: 4)
                    }
                    .disabled(!isValid)
                    .buttonStyle(.plain)
                }
                .padding(20)
            }
            .navigationTitle("Write Your Answer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        text = ""
                        isPresented = false
                    }
                    .font(.body.weight(.medium))
                    .foregroundColor(.white.opacity(0.7))
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty {
                            onAdd(trimmed)
                            text = ""
                            isPresented = false
                            HapticManager.shared.impact(style: .medium)
                        }
                    } label: {
                        Text("Add")
                            .font(.body.weight(.bold))
                            .foregroundColor(isValid ? accentColor : .white.opacity(0.25))
                    }
                    .disabled(!isValid)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isFocused = true
            }
        }
    }
}

// MARK: - Image Source Sheet (Themed violet photo/camera picker)

struct ImageSourceSheet: View {
    @Binding var isPresented: Bool
    var onTakePhoto: () -> Void
    var onChooseGallery: () -> Void
    let accentColor: Color

    var body: some View {
        ZStack {
            Color(red: 0.08, green: 0.08, blue: 0.12).ignoresSafeArea()

            VStack(spacing: 18) {
                VStack(spacing: 4) {
                    Text("Attach Image or Notes")
                        .font(.headline.weight(.bold))
                        .foregroundColor(.white)

                    Text("Capture your handwritten work or diagrams")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
                .padding(.top, 8)

                VStack(spacing: 12) {
                    Button {
                        isPresented = false
                        onTakePhoto()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "camera.fill")
                                .font(.body.weight(.semibold))
                                .foregroundColor(accentColor)
                                .frame(width: 38, height: 38)
                                .background(accentColor.opacity(0.14))
                                .clipShape(Circle())

                            Text("Take Photo")
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.white)

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.white.opacity(0.3))
                        }
                        .padding(14)
                        .background(Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.white.opacity(0.08), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)

                    Button {
                        isPresented = false
                        onChooseGallery()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "photo.on.rectangle.angled")
                                .font(.body.weight(.semibold))
                                .foregroundColor(accentColor)
                                .frame(width: 38, height: 38)
                                .background(accentColor.opacity(0.14))
                                .clipShape(Circle())

                            Text("Choose from Photos")
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.white)

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.white.opacity(0.3))
                        }
                        .padding(14)
                        .background(Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.white.opacity(0.08), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }

                Button("Cancel") {
                    isPresented = false
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.white.opacity(0.5))
                .padding(.top, 2)
            }
            .padding(24)
        }
        .presentationDetents([.height(300)])
        .presentationDragIndicator(.visible)
    }
}
