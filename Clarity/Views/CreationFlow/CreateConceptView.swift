//
//  CreateConceptView 2.swift
//  Clarity
//
//  Created by Abhinav Yadav on 22/02/26.
//

import SwiftUI
import SwiftData
import PhotosUI


struct CreateConceptView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss)      private var dismiss

    enum CreationMode {
        case createNew, pickExisting
    }

    var isQuickCreate: Bool = false

    @Query(sort: \Concept.title) private var allConcepts: [Concept]
    
    @State private var title     = ""
    @State private var creationMode: CreationMode = .createNew
    @State private var selectedExistingConcept: Concept? = nil
    @State private var appeared  = false

    private let signatureViolet = Color(red: 0.35, green: 0.40, blue: 0.82)

    private var canProceed: Bool {
        creationMode == .createNew ? !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty : selectedExistingConcept != nil
    }

    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.08).ignoresSafeArea()

            // Ambient background glow keyed to signature violet
            RadialGradient(
                colors: [signatureViolet.opacity(0.14), .clear],
                center: .top,
                startRadius: 20,
                endRadius: 400
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 28) {
                        // Badge & Title Header
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 8) {
                                Image(systemName: "book.closed.fill")
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(signatureViolet)
                                Text(isQuickCreate ? "STEP 1 · CONCEPT" : "NEW CONCEPT")
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(signatureViolet)
                                    .kerning(0.8)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(signatureViolet.opacity(0.12))
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(signatureViolet.opacity(0.25), lineWidth: 1))

                            Text(isQuickCreate ? "Choose or create a concept folder." : "What are you studying?")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundColor(.white)
                                .lineSpacing(4)
                        }
                        .offset(y: appeared ? 0 : 15)
                        .opacity(appeared ? 1 : 0)

                        if isQuickCreate && !allConcepts.isEmpty {
                            Picker("Mode", selection: $creationMode) {
                                Text("Create New").tag(CreationMode.createNew)
                                Text("Pick Existing").tag(CreationMode.pickExisting)
                            }
                            .pickerStyle(SegmentedPickerStyle())
                            .padding(.top, 4)
                        }

                        if creationMode == .createNew {
                            VStack(alignment: .leading, spacing: 8) {
                                ZStack(alignment: .leading) {
                                    if title.isEmpty {
                                        Text("e.g. Neuroscience…")
                                            .font(.system(size: 22, weight: .medium))
                                            .foregroundColor(.white.opacity(0.25))
                                    }

                                    TextField("", text: $title)
                                        .font(.system(size: 22, weight: .semibold))
                                        .foregroundColor(.white)
                                        .tint(signatureViolet)
                                        .autocorrectionDisabled()
                                }
                                .padding(18)
                                .background(Color.white.opacity(0.04))
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .stroke(title.isEmpty ? Color.white.opacity(0.08) : signatureViolet.opacity(0.55), lineWidth: 1)
                                )
                            }
                            .offset(y: appeared ? 0 : 20)
                            .opacity(appeared ? 1 : 0)
                        } else {
                            ScrollView(showsIndicators: false) {
                                VStack(spacing: 10) {
                                    ForEach(allConcepts) { concept in
                                        Button {
                                            withAnimation(.spring(response: 0.3)) {
                                                selectedExistingConcept = concept
                                            }
                                            HapticManager.shared.selection()
                                        } label: {
                                            HStack(spacing: 14) {
                                                ZStack {
                                                    Circle()
                                                        .fill(signatureViolet.opacity(0.15))
                                                        .frame(width: 38, height: 38)
                                                    Image(systemName: concept.isCustom ? "person.badge.plus" : "book.pages.fill")
                                                        .font(.system(size: 15, weight: .semibold))
                                                        .foregroundColor(signatureViolet)
                                                }
                                                VStack(alignment: .leading, spacing: 3) {
                                                    Text(concept.title)
                                                        .font(.subheadline.weight(.bold))
                                                        .foregroundColor(.white)
                                                    Text("\(concept.topics.count) topic\(concept.topics.count == 1 ? "" : "s")")
                                                        .font(.caption.weight(.medium))
                                                        .foregroundColor(.white.opacity(0.45))
                                                }
                                                Spacer()
                                                if selectedExistingConcept?.id == concept.id {
                                                    Image(systemName: "checkmark.circle.fill")
                                                        .font(.title3)
                                                        .foregroundColor(signatureViolet)
                                                        .transition(.scale.combined(with: .opacity))
                                                }
                                            }
                                            .padding(14)
                                            .background(
                                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                    .fill(selectedExistingConcept?.id == concept.id
                                                          ? signatureViolet.opacity(0.12)
                                                          : Color.white.opacity(0.04))
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                    .stroke(selectedExistingConcept?.id == concept.id
                                                            ? signatureViolet.opacity(0.5)
                                                            : Color.white.opacity(0.08),
                                                            lineWidth: 1)
                                            )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.bottom, 20)
                            }
                            .frame(maxHeight: 280)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .padding(.bottom, 120)
                }

                Spacer(minLength: 0)
            }

            // Bottom Primary Button
            VStack {
                Spacer()
                bottomButton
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
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(false)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 4) {
                    HStack(spacing: 4) {
                        Capsule()
                            .fill(signatureViolet)
                            .frame(width: 24, height: 4)
                            .shadow(color: signatureViolet.opacity(0.8), radius: 4)
                        if isQuickCreate {
                            Capsule()
                                .fill(Color.white.opacity(0.15))
                                .frame(width: 12, height: 4)
                        }
                    }
                    Text(isQuickCreate ? "1 of 2" : "1 of 1")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(.white.opacity(0.45))
                }
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .sensoryFeedback(.selection, trigger: selectedExistingConcept)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.85).delay(0.05)) {
                appeared = true
            }
        }
    }

    private var bottomButton: some View {
        Group {
            if isQuickCreate {
                let resolvedConcept = creationMode == .createNew ? Concept(title: title, isCustom: true) : selectedExistingConcept

                if let conceptToPass = resolvedConcept {
                    NavigationLink(destination: CreateTopicView(concept: conceptToPass).onAppear {
                        if creationMode == .createNew && conceptToPass.modelContext == nil {
                            modelContext.insert(conceptToPass)
                        }
                    }) {
                        HStack(spacing: 8) {
                            Text("Next: Add Topic")
                                .font(.headline.weight(.bold))
                            Image(systemName: "arrow.right")
                                .font(.subheadline.weight(.bold))
                        }
                        .foregroundColor(canProceed ? .white : .white.opacity(0.25))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            Group {
                                if canProceed {
                                    LinearGradient(
                                        colors: [signatureViolet, signatureViolet.opacity(0.75)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                } else {
                                    Color.white.opacity(0.06)
                                }
                            }
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .shadow(color: canProceed ? signatureViolet.opacity(0.45) : .clear, radius: 16, x: 0, y: 6)
                    }
                    .disabled(!canProceed)
                    .buttonStyle(.plain)
                }
            } else {
                Button {
                    guard canProceed else { return }
                    HapticManager.shared.impact(style: .rigid)
                    let newConcept = Concept(title: title.trimmingCharacters(in: .whitespacesAndNewlines), isCustom: true)
                    modelContext.insert(newConcept)
                    dismiss()
                } label: {
                    HStack(spacing: 8) {
                        Text("Create Concept")
                            .font(.headline.weight(.bold))
                        Image(systemName: "arrow.right")
                            .font(.subheadline.weight(.bold))
                    }
                    .foregroundColor(canProceed ? .white : .white.opacity(0.25))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        Group {
                            if canProceed {
                                LinearGradient(
                                    colors: [signatureViolet, signatureViolet.opacity(0.75)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            } else {
                                Color.white.opacity(0.06)
                            }
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: canProceed ? signatureViolet.opacity(0.45) : .clear, radius: 16, x: 0, y: 6)
                }
                .disabled(!canProceed)
                .buttonStyle(.plain)
            }
        }
    }
}

struct CreateTopicView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss)      private var dismiss

    let concept: Concept

    @State private var title      = ""
    @State private var question   = ""
    @State private var quickHint  = ""
    @State private var difficulty: Difficulty = .medium
    @State private var solutions: [SolutionMedia] = []

    @State private var currentStep = 0
    @State private var slideDirection: Edge = .trailing
    @State private var stepAppeared = false

    @State private var showingTextAdd          = false
    @State private var pendingTextSolution     = ""
    @State private var showingImageActionSheet = false
    @State private var showingCamera           = false
    @State private var showingGallery          = false
    @State private var cameraImageData: Data?  = nil
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @StateObject private var voiceRecorder = VoiceRecorder()

    private let totalSteps = 5
    private let signatureViolet = Color(red: 0.35, green: 0.40, blue: 0.82)

    private var stepConfig: (question: String, sub: String, icon: String, tag: String) {
        switch currentStep {
        case 0: return ("What's the topic called?",    "Give it a sharp, clear name.",                  "textformat.abc",       "TOPIC TITLE")
        case 1: return ("What will you ask yourself?", "Write the question you'll answer from memory.",  "questionmark.bubble",  "ACTIVE RECALL QUESTION")
        case 2: return ("Any quick hints?",            "A nudge, not the answer.",                     "lightbulb",            "QUICK HINT")
        case 3: return ("How hard is it?",             "Difficulty shapes your calibration scoring.",   "dial.medium",          "DIFFICULTY")
        case 4: return ("Add model solutions.",        "What's the correct answer? Use text, image or voice.", "checkmark.seal", "MODEL SOLUTIONS")
        default: return ("", "", "", "")
        }
    }

    private var canAdvance: Bool {
        switch currentStep {
        case 0: return !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case 1: return !question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case 2: return !quickHint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case 3: return true
        case 4: return !solutions.isEmpty
        default: return false
        }
    }

    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.08).ignoresSafeArea()

            // Ambient background glow
            RadialGradient(
                colors: [signatureViolet.opacity(0.12), .clear],
                center: .top,
                startRadius: 20,
                endRadius: 400
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    ZStack {
                        stepContent
                            .id(currentStep)
                            .transition(
                                .asymmetric(
                                    insertion: .move(edge: slideDirection).combined(with: .opacity),
                                    removal: .move(edge: slideDirection == .trailing ? .leading : .trailing).combined(with: .opacity)
                                )
                            )
                    }
                    .animation(.spring(response: 0.45, dampingFraction: 0.85), value: currentStep)
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .padding(.bottom, 120)
                }

                Spacer(minLength: 0)
            }

            // Bottom Navigation
            VStack {
                Spacer()
                bottomNav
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
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    if currentStep > 0 {
                        goBack()
                    } else {
                        dismiss()
                    }
                    HapticManager.shared.selection()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.semibold))
                        .foregroundColor(.white)
                }
            }

            ToolbarItem(placement: .principal) {
                VStack(spacing: 4) {
                    HStack(spacing: 4) {
                        ForEach(0..<totalSteps, id: \.self) { i in
                            Capsule()
                                .fill(i <= currentStep ? signatureViolet : Color.white.opacity(0.15))
                                .frame(width: i == currentStep ? 24 : 12, height: 4)
                                .shadow(color: i == currentStep ? signatureViolet.opacity(0.8) : .clear, radius: 4)
                                .animation(.spring(response: 0.4), value: currentStep)
                        }
                    }
                    Text("\(currentStep + 1) of \(totalSteps)")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(.white.opacity(0.45))
                }
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .sheet(isPresented: $showingTextAdd) {
            TextInputSheet(
                isPresented: $showingTextAdd,
                text: $pendingTextSolution,
                onAdd: { newText in
                    solutions.append(SolutionMedia(type: .text, textContent: newText))
                },
                accentColor: signatureViolet
            )
        }
        .sheet(isPresented: $showingImageActionSheet) {
            ImageSourceSheet(
                isPresented: $showingImageActionSheet,
                onTakePhoto: { showingCamera = true },
                onChooseGallery: { showingGallery = true },
                accentColor: signatureViolet
            )
        }
        .photosPicker(isPresented: $showingGallery, selection: $selectedPhotoItem, matching: .images, photoLibrary: .shared())
        .sheet(isPresented: $showingCamera) {
            CameraPicker(selectedImageData: $cameraImageData).ignoresSafeArea()
        }
        .onChange(of: cameraImageData) { _, newData in
            if let data = newData { solutions.append(SolutionMedia(type: .image, imageData: data)); cameraImageData = nil }
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    solutions.append(SolutionMedia(type: .image, imageData: data))
                }
                selectedPhotoItem = nil
            }
        }
    }

    @ViewBuilder
    private var stepContent: some View {
        switch currentStep {
        case 0: textInputStep(binding: $title,    placeholder: "e.g. Value Types vs Reference Types", multiline: false)
        case 1: textInputStep(binding: $question, placeholder: "e.g. What is the fundamental difference between struct and class in Swift?", multiline: true)
        case 2: textInputStep(binding: $quickHint, placeholder: "e.g. Think about stack vs heap memory and mutability", multiline: false)
        case 3: difficultyStep
        case 4: solutionsStep
        default: EmptyView()
        }
    }

    private func textInputStep(binding: Binding<String>, placeholder: String, multiline: Bool) -> some View {
        VStack(alignment: .leading, spacing: 24) {
            // Header
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: stepConfig.icon)
                        .font(.caption2.weight(.bold))
                        .foregroundColor(signatureViolet)
                    Text(stepConfig.tag)
                        .font(.caption2.weight(.bold))
                        .foregroundColor(signatureViolet)
                        .kerning(0.8)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(signatureViolet.opacity(0.12))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(signatureViolet.opacity(0.25), lineWidth: 1))

                Text(stepConfig.question)
                    .font(.title.weight(.bold))
                    .foregroundColor(.white)

                Text(stepConfig.sub)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.6))
            }

            // Input card
            VStack(alignment: .leading, spacing: 0) {
                if multiline {
                    ZStack(alignment: .topLeading) {
                        if binding.wrappedValue.isEmpty {
                            Text(placeholder)
                                .font(.body)
                                .foregroundColor(.white.opacity(0.25))
                                .padding(16)
                        }

                        TextEditor(text: binding)
                            .font(.body)
                            .foregroundColor(.white)
                            .tint(signatureViolet)
                            .scrollContentBackground(.hidden)
                            .frame(minHeight: 120, maxHeight: 180)
                            .padding(12)
                            .autocorrectionDisabled()
                    }
                    .background(Color.white.opacity(0.04))
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(binding.wrappedValue.isEmpty ? Color.white.opacity(0.08) : signatureViolet.opacity(0.55), lineWidth: 1)
                    )
                } else {
                    ZStack(alignment: .leading) {
                        if binding.wrappedValue.isEmpty {
                            Text(placeholder)
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(.white.opacity(0.25))
                        }

                        TextField("", text: binding)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .tint(signatureViolet)
                            .autocorrectionDisabled()
                    }
                    .padding(18)
                    .background(Color.white.opacity(0.04))
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(binding.wrappedValue.isEmpty ? Color.white.opacity(0.08) : signatureViolet.opacity(0.55), lineWidth: 1)
                    )
                }
            }
        }
    }

    private var difficultyStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: stepConfig.icon)
                        .font(.caption2.weight(.bold))
                        .foregroundColor(signatureViolet)
                    Text(stepConfig.tag)
                        .font(.caption2.weight(.bold))
                        .foregroundColor(signatureViolet)
                        .kerning(0.8)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(signatureViolet.opacity(0.12))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(signatureViolet.opacity(0.25), lineWidth: 1))

                Text(stepConfig.question)
                    .font(.title.weight(.bold))
                    .foregroundColor(.white)

                Text(stepConfig.sub)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.6))
            }

            VStack(spacing: 12) {
                ForEach(Difficulty.allCases, id: \.self) { diff in
                    Button {
                        withAnimation(.spring(response: 0.35)) { difficulty = diff }
                        HapticManager.shared.selection()
                    } label: {
                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(signatureViolet.opacity(difficulty == diff ? 0.25 : 0.08))
                                    .frame(width: 44, height: 44)
                                Image(systemName: diff == .easy ? "gauge.with.dots.needle.33percent" : (diff == .medium ? "gauge.with.dots.needle.50percent" : "flame.fill"))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(difficulty == diff ? signatureViolet : .white.opacity(0.8))
                            }

                            VStack(alignment: .leading, spacing: 3) {
                                Text(diff.rawValue.capitalized)
                                    .font(.headline.weight(.bold))
                                    .foregroundColor(.white)

                                Text(difficultySubtitle(diff))
                                    .font(.caption.weight(.medium))
                                    .foregroundColor(.white.opacity(0.55))
                            }

                            Spacer()

                            Image(systemName: difficulty == diff ? "checkmark.circle.fill" : "circle")
                                .font(.title3.weight(.semibold))
                                .foregroundColor(difficulty == diff ? signatureViolet : .white.opacity(0.2))
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(
                                    difficulty == diff
                                    ? LinearGradient(colors: [signatureViolet.opacity(0.16), signatureViolet.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                    : LinearGradient(colors: [Color.white.opacity(0.04), Color.white.opacity(0.02)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(
                                    difficulty == diff ? signatureViolet.opacity(0.55) : Color.white.opacity(0.08),
                                    lineWidth: difficulty == diff ? 1.5 : 1
                                )
                        )
                        .shadow(color: difficulty == diff ? signatureViolet.opacity(0.25) : .clear, radius: 10, x: 0, y: 4)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func difficultySubtitle(_ diff: Difficulty) -> String {
        switch diff {
        case .easy:   return "Foundational recall · builds confidence"
        case .medium: return "Solid understanding required"
        case .hard:   return "Deep mastery · tests real comprehension"
        }
    }

    private var solutionsStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: stepConfig.icon)
                        .font(.caption2.weight(.bold))
                        .foregroundColor(signatureViolet)
                    Text(stepConfig.tag)
                        .font(.caption2.weight(.bold))
                        .foregroundColor(signatureViolet)
                        .kerning(0.8)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(signatureViolet.opacity(0.12))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(signatureViolet.opacity(0.25), lineWidth: 1))

                Text(stepConfig.question)
                    .font(.title.weight(.bold))
                    .foregroundColor(.white)

                Text(stepConfig.sub)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.6))
            }

            if !solutions.isEmpty {
                VStack(spacing: 10) {
                    ForEach(solutions) { solution in
                        solutionChip(solution)
                    }
                }
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "tray")
                        .font(.title2.weight(.medium))
                        .foregroundColor(signatureViolet.opacity(0.6))
                    Text("Add model answer via text, photo, or voice")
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
                mediaGridButton(icon: "text.alignleft", label: "Text") {
                    showingTextAdd = true
                    HapticManager.shared.selection()
                }
                mediaGridButton(icon: "camera.viewfinder", label: "Image") {
                    showingImageActionSheet = true
                    HapticManager.shared.selection()
                }

                Button {
                    if voiceRecorder.isRecording {
                        if let data = voiceRecorder.stopRecording() {
                            withAnimation(.spring()) {
                                solutions.append(SolutionMedia(type: .voice, audioData: data))
                            }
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
                                    colors: [signatureViolet.opacity(0.2), signatureViolet.opacity(0.1)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            }
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(voiceRecorder.isRecording ? Color.red.opacity(0.6) : signatureViolet.opacity(0.3), lineWidth: 1)
                    )
                    .scaleEffect(voiceRecorder.isRecording ? 1.03 : 1.0)
                    .animation(.spring(response: 0.3), value: voiceRecorder.isRecording)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func solutionChip(_ solution: SolutionMedia) -> some View {
        HStack(spacing: 12) {
            Image(systemName: solution.type == .text ? "text.alignleft"
                           : solution.type == .image ? "photo"
                           : "waveform")
                .font(.footnote.weight(.semibold))
                .foregroundColor(signatureViolet)
                .frame(width: 32, height: 32)
                .background(signatureViolet.opacity(0.15))
                .clipShape(Circle())

            Group {
                if solution.type == .text {
                    Text(solution.textContent ?? "")
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .lineLimit(2)
                } else if solution.type == .image, let data = solution.imageData, let img = UIImage(data: data) {
                    Image(uiImage: img)
                        .resizable().scaledToFill()
                        .frame(width: 44, height: 34)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else if solution.type == .voice {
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
                withAnimation(.spring()) { solutions.removeAll { $0.id == solution.id } }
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
                .stroke(signatureViolet.opacity(0.25), lineWidth: 1)
        )
        .transition(.move(edge: .leading).combined(with: .opacity))
    }

    private func mediaGridButton(icon: String, label: String, action: @escaping () -> Void) -> some View {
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
                    colors: [signatureViolet.opacity(0.2), signatureViolet.opacity(0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(signatureViolet.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var bottomNav: some View {
        Button {
            if currentStep < totalSteps - 1 {
                goNext()
            } else {
                saveTopic()
            }
        } label: {
            HStack(spacing: 8) {
                Text(currentStep == totalSteps - 1 ? "Save Topic" : "Next")
                    .font(.headline.weight(.bold))
                Image(systemName: currentStep == totalSteps - 1 ? "checkmark" : "arrow.right")
                    .font(.subheadline.weight(.bold))
            }
            .foregroundColor(canAdvance ? .white : .white.opacity(0.25))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                Group {
                    if canAdvance {
                        LinearGradient(
                            colors: [signatureViolet, signatureViolet.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    } else {
                        Color.white.opacity(0.06)
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(
                color: canAdvance ? signatureViolet.opacity(0.45) : .clear,
                radius: 14, x: 0, y: 5
            )
            .animation(.spring(response: 0.35), value: canAdvance)
        }
        .disabled(!canAdvance)
        .buttonStyle(.plain)
    }

    private func goNext() {
        guard canAdvance else { return }
        HapticManager.shared.selection()
        slideDirection = .trailing
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
            currentStep += 1
        }
    }

    private func goBack() {
        slideDirection = .leading
        HapticManager.shared.selection()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
            currentStep -= 1
        }
    }

    private func saveTopic() {
        guard canAdvance else { return }
        HapticManager.shared.impact(style: .rigid)
        let newTopic = Topic(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            question: question.trimmingCharacters(in: .whitespacesAndNewlines),
            quickHint: quickHint.trimmingCharacters(in: .whitespacesAndNewlines),
            difficulty: difficulty,
            solution: solutions
        )
        concept.topics.append(newTopic)
        dismiss()
    }
}
