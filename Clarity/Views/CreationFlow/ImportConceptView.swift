
import SwiftUI
import SwiftData
import PhotosUI
import PDFKit
import UniformTypeIdentifiers

private struct EditableTopicDraft: Identifiable {
    let id = UUID()
    var title: String
    var question: String
    var quickHint: String
    var modelAnswer: String
    var difficulty: Difficulty

    init(from draft: GeneratedTopicDraft) {
        self.title = draft.title
        self.question = draft.question
        self.quickHint = draft.quickHint
        self.modelAnswer = draft.modelAnswer
        self.difficulty = Difficulty(rawValue: draft.difficulty.capitalized) ?? .medium
    }
}

struct ImportConceptView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss)      private var dismiss

    private enum Phase { case input, generating, review, failed }

    @State private var phase: Phase = .input
    @State private var sourceText = ""
    @State private var conceptTitle = ""
    @State private var draftTopics: [EditableTopicDraft] = []
    @State private var errorMessage = ""

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var isExtractingPhoto = false

    @State private var showingPDFImporter = false
    @State private var pdfImportError: String?

    @State private var statusMessageIndex = 0
    private let statusMessages = [
        "Reading your notes…",
        "Finding the key ideas…",
        "Writing questions…",
        "Double-checking accuracy…"
    ]

    private let accent = Color(red: 0.35, green: 0.40, blue: 0.82)

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                switch phase {
                case .input:      inputPhase
                case .generating: generatingPhase
                case .review:     reviewPhase
                case .failed:     failedPhase
                }
            }
            .navigationTitle("Import from Notes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if phase != .input {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                                .frame(width: 34, height: 34)
                                .background(Color.white.opacity(0.1))
                                .clipShape(Circle())
                        }
                    }
                }
            }
            .toolbar(phase == .input ? .hidden : .visible, for: .navigationBar)
            .toolbar(.hidden, for: .tabBar)
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            Task { await extractText(from: newItem) }
        }
        .fileImporter(isPresented: $showingPDFImporter, allowedContentTypes: [.pdf]) { result in
            switch result {
            case .success(let url):
                extractText(fromPDFAt: url)
            case .failure:
                pdfImportError = "Couldn't import that file."
            }
        }
        .alert(
            "Import Failed",
            isPresented: Binding(
                get: { pdfImportError != nil },
                set: { if !$0 { pdfImportError = nil } }
            )
        ) {
            Button("OK") { pdfImportError = nil }
        } message: {
            Text(pdfImportError ?? "")
        }
    }


    // MARK: - Input

    private var inputPhase: some View {
        VStack(spacing: 20) {
            // Custom Header
            HStack(alignment: .top) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white.opacity(0.7))
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Circle())
                }
                
                Spacer()
                
                VStack(spacing: 6) {
                    Text("Import Material")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    Text("Paste text, scan a document, or upload\na file for AI extraction.")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 4)
                
                Spacer()
                
                // Invisible spacer to balance the X button
                Color.clear.frame(width: 36, height: 36)
            }
            .padding(.horizontal)
            .padding(.top, 16)
            
            // Main Text Widget
            ZStack(alignment: .topLeading) {
                // Background
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(white: 0.12, opacity: 0.6))
                    .shadow(color: Color.cyan.opacity(0.15), radius: 20, x: 0, y: 0)
                
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                
                if sourceText.isEmpty {
                    Text("Paste your notes here...")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.3))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 20)
                }
                
                TextEditor(text: $sourceText)
                    .scrollContentBackground(.hidden)
                    .foregroundColor(.white)
                    .padding(16)
                    .tint(.cyan)
            }
            .frame(maxHeight: .infinity)
            .padding(.horizontal)
            
            // Secondary Widgets
            HStack(spacing: 16) {
                // Left: Scan Document
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    VStack(spacing: 12) {
                        Text("Scan Document")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                        
                        if isExtractingPhoto {
                            ProgressView().tint(.cyan)
                        } else {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.cyan)
                                .shadow(color: Color.cyan.opacity(0.6), radius: 10, x: 0, y: 0)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .aspectRatio(1.0, contentMode: .fit)
                    .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color(white: 0.12, opacity: 0.6)))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.1), lineWidth: 0.5))
                }
                .disabled(isExtractingPhoto)
                .buttonStyle(.plain)
                
                // Right: Upload PDF
                Button {
                    showingPDFImporter = true
                } label: {
                    VStack(spacing: 12) {
                        Text("Upload PDF")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Image(systemName: "folder.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.purple)
                            .shadow(color: Color.purple.opacity(0.6), radius: 10, x: 0, y: 0)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .aspectRatio(1.0, contentMode: .fit)
                    .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color(white: 0.12, opacity: 0.6)))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.1), lineWidth: 0.5))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal)
            
            // Bottom Action
            let isInputValid = !sourceText.trimmingCharacters(in: .whitespaces).isEmpty
            
            Button {
                HapticManager.shared.impact(style: .rigid)
                Task { await runGeneration() }
            } label: {
                HStack(spacing: 8) {
                    Text("Generate Questions ✨")
                        .font(.system(size: 18, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(Color(red: 0.35, green: 0.40, blue: 0.82)) // Indigo
                .clipShape(Capsule())
                .shadow(color: isInputValid ? Color(red: 0.35, green: 0.40, blue: 0.82).opacity(0.6) : .clear, radius: 15, x: 0, y: 8)
                .opacity(isInputValid ? 1.0 : 0.3)
                .animation(.spring(), value: isInputValid)
            }
            .disabled(!isInputValid)
            .padding(.horizontal)
            .padding(.bottom, 24)
        }
    }

    private func extractText(from item: PhotosPickerItem?) async {
        guard let item else { return }
        isExtractingPhoto = true
        defer { isExtractingPhoto = false; selectedPhotoItem = nil }

        guard let data = try? await item.loadTransferable(type: Data.self) else { return }
        guard let ocrResult = try? await ImageOCRTool().call(
            arguments: .init(base64ImageData: data.base64EncodedString())
        ) else { return }

        if !sourceText.isEmpty { sourceText += "\n\n" }
        sourceText += ocrResult
    }

    private func extractText(fromPDFAt url: URL) {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer { if didAccess { url.stopAccessingSecurityScopedResource() } }

        guard let document = PDFDocument(url: url) else {
            pdfImportError = "Couldn't open that PDF."
            return
        }
        guard let text = document.string,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            pdfImportError = "This PDF doesn't have selectable text — try attaching it as a photo instead."
            return
        }

        if !sourceText.isEmpty { sourceText += "\n\n" }
        sourceText += text
    }


    // MARK: - Generating

    private var generatingPhase: some View {
        VStack(spacing: 18) {
            ProgressView().tint(accent).scaleEffect(1.3)
            Text(statusMessages[statusMessageIndex])
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.textSecondary)
                .id(statusMessageIndex)
                .transition(.opacity)
                .animation(.easeInOut(duration: 0.4), value: statusMessageIndex)
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_800_000_000)
                statusMessageIndex = (statusMessageIndex + 1) % statusMessages.count
            }
        }
    }

    private func runGeneration() async {
        statusMessageIndex = 0
        withAnimation { phase = .generating }
        do {
            let draft = try await ConceptGenerationEngine.shared.generate(sourceText: sourceText)
            conceptTitle = draft.conceptTitle
            draftTopics = draft.topics.map(EditableTopicDraft.init)
            withAnimation { phase = .review }
        } catch {
            errorMessage = error.localizedDescription
            withAnimation { phase = .failed }
        }
    }


    // MARK: - Failed

    private var failedPhase: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 44))
                .foregroundColor(.warning)
            Text(errorMessage)
                .font(.subheadline.weight(.medium))
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button {
                withAnimation { phase = .input }
            } label: {
                Text("Try Again")
                    .font(.system(.headline, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 14)
                    .background(Color.white)
                    .clipShape(Capsule())
            }
        }
    }


    // MARK: - Review

    private var reviewPhase: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {

                    VStack(alignment: .leading, spacing: 8) {
                        Text("CONCEPT NAME")
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(accent)
                            .kerning(1.0)
                        TextField("", text: $conceptTitle)
                            .font(.system(.title2, weight: .bold))
                            .foregroundColor(.textPrimary)
                            .tint(accent)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)

                    Text("\(draftTopics.count) question\(draftTopics.count == 1 ? "" : "s") generated — review and edit before saving.")
                        .font(.footnote.weight(.medium))
                        .foregroundColor(.textTertiary)
                        .padding(.horizontal, 24)

                    VStack(spacing: 14) {
                        ForEach($draftTopics) { $topic in
                            draftTopicCard($topic)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 140)
                }
            }

            VStack {
                Spacer()
                saveButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                    .background(
                        LinearGradient(
                            colors: [.clear, Color.appBackground],
                            startPoint: .top, endPoint: .bottom
                        )
                        .frame(height: 110)
                        .ignoresSafeArea()
                    )
            }
        }
    }

    private func draftTopicCard(_ topic: Binding<EditableTopicDraft>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                TextField("Title", text: topic.title)
                    .font(.system(.subheadline, weight: .bold))
                    .foregroundColor(.textPrimary)
                Spacer()
                Button {
                    withAnimation(.spring()) {
                        draftTopics.removeAll { $0.id == topic.wrappedValue.id }
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.textTertiary)
                        .frame(width: 22, height: 22)
                        .background(Color.cardBorder.opacity(0.4))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }

            TextField("Question", text: topic.question, axis: .vertical)
                .font(.system(.footnote, weight: .medium))
                .foregroundColor(.textPrimary)

            TextField("Hint", text: topic.quickHint)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(accent)

            TextField("Model answer", text: topic.modelAnswer, axis: .vertical)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.textSecondary)

            HStack(spacing: 8) {
                ForEach(Difficulty.allCases, id: \.self) { level in
                    Button {
                        topic.wrappedValue.difficulty = level
                    } label: {
                        Text(level.rawValue)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(topic.wrappedValue.difficulty == level ? .black : .white.opacity(0.5))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule().fill(topic.wrappedValue.difficulty == level ? level.color : Color.white.opacity(0.05))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 2)
        }
        .padding(14)
        .background(Color.secondaryCTA)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.cardBorder, lineWidth: 1))
    }

    private var saveButton: some View {
        Button {
            saveAll()
        } label: {
            HStack(spacing: 8) {
                Text("Save \(draftTopics.count) Topic\(draftTopics.count == 1 ? "" : "s")")
                    .font(.system(.headline, weight: .bold))
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .bold))
            }
            .foregroundColor(canSave ? Color(red: 0.04, green: 0.1, blue: 0.08) : .white.opacity(0.2))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(canSave ? accent : Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: canSave ? accent.opacity(0.4) : .clear, radius: 16, x: 0, y: 6)
        }
        .disabled(!canSave)
        .buttonStyle(.plain)
    }

    private var canSave: Bool {
        !conceptTitle.trimmingCharacters(in: .whitespaces).isEmpty && !draftTopics.isEmpty
    }

    private func saveAll() {
        guard canSave else { return }
        HapticManager.shared.impact(style: .rigid)

        let concept = Concept(title: conceptTitle, isCustom: true)
        for draft in draftTopics {
            let topic = Topic(
                title: draft.title,
                question: draft.question,
                quickHint: draft.quickHint,
                difficulty: draft.difficulty,
                solution: [SolutionMedia(type: .text, textContent: draft.modelAnswer)]
            )
            concept.topics.append(topic)
        }
        modelContext.insert(concept)
        dismiss()
    }
}
