

import SwiftUI
import SwiftData

struct LibraryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Concept.title) private var allConcepts: [Concept]
    @State private var showingImportSheet = false

    // Edit state
    @State private var editingConcept: Concept? = nil
    @State private var editConceptName = ""
    @State private var conceptToDelete: Concept? = nil
    @State private var showDeleteConceptAlert = false

    private let signatureViolet = Color(red: 0.35, green: 0.40, blue: 0.82)

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.05, blue: 0.08).ignoresSafeArea()
                
                List {
                    if allConcepts.isEmpty {
                        EmptyLibraryState()
                            .padding(.top, 60)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    } else {
                        HStack {
                            Text("\(allConcepts.count) CONCEPT\(allConcepts.count == 1 ? "" : "S")")
                                .font(.system(size: 11, weight: .black))
                                .foregroundColor(.white.opacity(0.3))
                                .kerning(0.8)
                            Spacer()
                        }
                        .padding(.horizontal, 4)
                        .padding(.top, 4)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))

                        ForEach(allConcepts) { concept in
                            ZStack {
                                NavigationLink(destination: TopicListView(concept: concept)) {
                                    EmptyView()
                                }
                                .opacity(0)
                                
                                ConceptFolderCard(concept: concept)
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 7, leading: 16, bottom: 7, trailing: 16))
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    conceptToDelete = concept
                                    showDeleteConceptAlert = true
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                Button {
                                    editConceptName = concept.title
                                    editingConcept = concept
                                    HapticManager.shared.impact(style: .medium)
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(signatureViolet)
                            }
                            .contextMenu {
                                Button {
                                    editConceptName = concept.title
                                    editingConcept = concept
                                } label: {
                                    Label("Edit Name", systemImage: "pencil")
                                }
                                Button(role: .destructive) {
                                    conceptToDelete = concept
                                    showDeleteConceptAlert = true
                                } label: {
                                    Label("Delete Concept", systemImage: "trash")
                                }
                            }
                        }
                    }
                    
                    Color.clear.frame(height: 120)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Library")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingImportSheet = true
                        HapticManager.shared.impact(style: .medium)
                    } label: {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(signatureViolet)
                            .frame(width: 36, height: 36)
                            .background(signatureViolet.opacity(0.15))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(signatureViolet.opacity(0.35), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(destination: CreateConceptView()) {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(signatureViolet)
                            .frame(width: 36, height: 36)
                            .background(signatureViolet.opacity(0.15))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(signatureViolet.opacity(0.35), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .simultaneousGesture(TapGesture().onEnded {
                        HapticManager.shared.impact(style: .medium)
                    })
                }
            }
        }
        .sheet(isPresented: $showingImportSheet) { ImportConceptView() }
        // Concept rename sheet
        .sheet(item: $editingConcept) { concept in
            EditConceptSheet(concept: concept, name: $editConceptName)
        }
        // Delete confirmation
        .alert("Delete Concept?", isPresented: $showDeleteConceptAlert) {
            Button("Cancel", role: .cancel) { conceptToDelete = nil }
            Button("Delete", role: .destructive) {
                if let concept = conceptToDelete {
                    withAnimation {
                        modelContext.delete(concept)
                        try? modelContext.save()
                    }
                    conceptToDelete = nil
                }
            }
        } message: {
            Text("This will permanently delete \"\(conceptToDelete?.title ?? "")\" and all its topics. This cannot be undone.")
        }
    }
}



struct ConceptFolderCard: View {
    let concept: Concept
    private let signatureViolet = Color(red: 0.35, green: 0.40, blue: 0.82)

    private var accentColor: Color  {
        concept.isCustom ? Color(red: 0.55, green: 0.35, blue: 0.88) : signatureViolet
    }

    private var gradientColors: [Color] {
        concept.isCustom
            ? [Color(red: 0.48, green: 0.24, blue: 0.78), Color(red: 0.32, green: 0.12, blue: 0.58)]
            : [Color(red: 0.35, green: 0.40, blue: 0.82), Color(red: 0.22, green: 0.26, blue: 0.62)]
    }

    var body: some View {
        HStack(spacing: 16) {
            // Icon Badge
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: gradientColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 48, height: 48)
                
                Image(systemName: concept.isCustom ? "folder.fill" : "book.pages.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.2), radius: 2)
            }
            .overlay(Circle().stroke(Color.white.opacity(0.15), lineWidth: 1))
            .shadow(color: accentColor.opacity(0.35), radius: 8, x: 0, y: 4)

            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(concept.title)
                    .font(.system(.headline, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    HStack(spacing: 4) {
                        Image(systemName: "doc.text")
                            .font(.system(size: 10, weight: .semibold))
                        Text("\(concept.topics.count) topic\(concept.topics.count == 1 ? "" : "s")")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundColor(accentColor.opacity(0.95))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(accentColor.opacity(0.15))
                    .clipShape(Capsule())
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white.opacity(0.25))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
    }
}

struct EmptyLibraryState: View {
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
          
                Circle()
                    .stroke(Color.white.opacity(0.05), lineWidth: 1)
                    .frame(width: 100, height: 100)

                Circle()
                    .fill(Color.white.opacity(0.04))
                    .frame(width: 84, height: 84)

                Image(systemName: "folder.badge.questionmark")
                    .font(.system(size: 34, weight: .medium))
                    .foregroundColor(.white.opacity(0.3))
            }

            VStack(spacing: 8) {
                Text("Nothing Here Yet")
                    .font(.system(.title3, weight: .bold))
                    .foregroundColor(.white)

                Text("Tap + to create your first concept folder.")
                    .font(.system(.subheadline, weight: .medium))
                    .foregroundColor(.white.opacity(0.45))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
        }
        .frame(maxWidth: .infinity)
    }
}



struct TopicListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let concept: Concept
    @State private var showingImportSheet = false
    private let signatureViolet = Color(red: 0.35, green: 0.40, blue: 0.82)

    // Edit state
    @State private var showEditConceptName = false
    @State private var conceptNameEdit = ""
    @State private var showDeleteConceptAlert = false
    @State private var editingTopic: Topic? = nil
    @State private var topicToDelete: Topic? = nil
    @State private var showDeleteTopicAlert = false

    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.08).ignoresSafeArea()

            // Ambient background glow
            RadialGradient(
                colors: [signatureViolet.opacity(0.1), .clear],
                center: .top,
                startRadius: 20,
                endRadius: 380
            )
            .ignoresSafeArea()

            if concept.topics.isEmpty {
                EmptyTopicListView(concept: concept, showingImportSheet: $showingImportSheet)
                    .padding(.horizontal, 24)
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(concept.topics.count) TOPIC\(concept.topics.count == 1 ? "" : "S") AVAILABLE")
                                .font(.system(size: 11, weight: .black))
                                .foregroundColor(.white.opacity(0.35))
                                .kerning(0.8)

                            Text("Select a topic to test your recall.")
                                .font(.system(.subheadline, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(.horizontal)
                        .padding(.top, 10)

                        LazyVStack(spacing: 12) {
                            ForEach(concept.topics) { topic in
                                NavigationLink {
                                    TestWizardView(topic: topic)
                                } label: {
                                    TopicRowCard(topic: topic)
                                }
                                .buttonStyle(.plain)
                                .simultaneousGesture(TapGesture().onEnded {
                                    HapticManager.shared.impact(style: .light)
                                })
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        topicToDelete = topic
                                        showDeleteTopicAlert = true
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    Button {
                                        editingTopic = topic
                                        HapticManager.shared.impact(style: .medium)
                                    } label: {
                                        Label("Edit", systemImage: "pencil")
                                    }
                                    .tint(signatureViolet)
                                }
                                .contextMenu {
                                    Button {
                                        editingTopic = topic
                                    } label: {
                                        Label("Edit Topic", systemImage: "pencil")
                                    }
                                    Button {
                                        topic.isBookmarked.toggle()
                                        HapticManager.shared.impact(style: .light)
                                    } label: {
                                        Label(
                                            topic.isBookmarked ? "Remove Bookmark" : "Bookmark",
                                            systemImage: topic.isBookmarked ? "bookmark.slash" : "bookmark"
                                        )
                                    }
                                    Button(role: .destructive) {
                                        topicToDelete = topic
                                        showDeleteTopicAlert = true
                                    } label: {
                                        Label("Delete Topic", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 100)
                    }
                }
            }
        }
        .navigationTitle(concept.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                // Ellipsis menu for concept-level actions
                Menu {
                    Button {
                        conceptNameEdit = concept.title
                        showEditConceptName = true
                    } label: {
                        Label("Edit Concept Name", systemImage: "pencil")
                    }
                    Button(role: .destructive) {
                        showDeleteConceptAlert = true
                    } label: {
                        Label("Delete Concept", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(signatureViolet)
                        .frame(width: 36, height: 36)
                        .background(signatureViolet.opacity(0.15))
                        .clipShape(Circle())
                        .overlay(Circle().stroke(signatureViolet.opacity(0.35), lineWidth: 1))
                }
            }

            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink(destination: CreateTopicView(concept: concept)) {
                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(signatureViolet)
                        .frame(width: 36, height: 36)
                        .background(signatureViolet.opacity(0.15))
                        .clipShape(Circle())
                        .overlay(Circle().stroke(signatureViolet.opacity(0.35), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .simultaneousGesture(TapGesture().onEnded {
                    HapticManager.shared.impact(style: .medium)
                })
            }
        }
        .sheet(isPresented: $showingImportSheet) { ImportConceptView() }
        // Concept rename sheet (from ellipsis menu)
        .sheet(isPresented: $showEditConceptName) {
            EditConceptSheet(concept: concept, name: $conceptNameEdit)
        }
        // Topic edit sheet
        .sheet(item: $editingTopic) { topic in
            EditTopicSheet(topic: topic)
        }
        // Delete concept confirmation
        .alert("Delete Concept?", isPresented: $showDeleteConceptAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                withAnimation {
                    modelContext.delete(concept)
                    try? modelContext.save()
                }
                dismiss()
            }
        } message: {
            Text("This will permanently delete \"\(concept.title)\" and all its topics. This cannot be undone.")
        }
        // Delete topic confirmation
        .alert("Delete Topic?", isPresented: $showDeleteTopicAlert) {
            Button("Cancel", role: .cancel) { topicToDelete = nil }
            Button("Delete", role: .destructive) {
                if let topic = topicToDelete {
                    withAnimation {
                        modelContext.delete(topic)
                        try? modelContext.save()
                    }
                    topicToDelete = nil
                }
            }
        } message: {
            Text("This will permanently delete \"\(topicToDelete?.title ?? "")\" and all its attempt history. This cannot be undone.")
        }
    }
}

struct EmptyTopicListView: View {
    let concept: Concept
    @Binding var showingImportSheet: Bool
    private let signatureViolet = Color(red: 0.35, green: 0.40, blue: 0.82)

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            // Glowing Icon Badge
            ZStack {
                Circle()
                    .fill(signatureViolet.opacity(0.08))
                    .frame(width: 100, height: 100)
                    .blur(radius: 8)

                Circle()
                    .fill(Color.white.opacity(0.04))
                    .frame(width: 80, height: 80)
                    .overlay(Circle().stroke(signatureViolet.opacity(0.3), lineWidth: 1))

                Image(systemName: "sparkles.rectangle.stack.fill")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(signatureViolet)
            }

            VStack(spacing: 10) {
                Text("No topics in this folder yet")
                    .font(.title3.weight(.bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                Text("Add your first active recall question, hint, and model solution to start training your calibration.")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.horizontal, 16)
            }

            VStack(spacing: 12) {
                NavigationLink(destination: CreateTopicView(concept: concept)) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                            .font(.subheadline.weight(.bold))
                        Text("Add First Topic")
                            .font(.headline.weight(.bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [signatureViolet, signatureViolet.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: signatureViolet.opacity(0.45), radius: 16, x: 0, y: 6)
                }
                .buttonStyle(.plain)

                Button {
                    showingImportSheet = true
                    HapticManager.shared.impact(style: .medium)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.subheadline.weight(.semibold))
                        Text("Import from Notes with AI")
                            .font(.subheadline.weight(.semibold))
                    }
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.06))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(Color.white.opacity(0.08), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 8)

            Spacer()
            Spacer()
        }
    }
}



struct TopicRowCard: View {
    let topic: Topic
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        HStack(spacing: 0) {

            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(topic.difficulty.color)
                .frame(width: 4)
                .padding(.vertical, 14)
                .padding(.leading, 14)

            HStack(spacing: 14) {

           
                ZStack {
                    Circle()
                        .fill(topic.difficulty.color.opacity(0.12))
                        .frame(width: 44, height: 44)
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(topic.difficulty.color)
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text(topic.title)
                        .font(.system(.headline, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)

                    Text(topic.quickHint)
                        .font(.system(.caption, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))
                        .lineLimit(1)

                    Text(topic.difficultyRaw.uppercased())
                        .font(.system(size: 9, weight: .black))
                        .kerning(0.5)
                        .foregroundColor(topic.difficulty.color)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(topic.difficulty.color.opacity(0.12))
                        .clipShape(Capsule())
                }

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        topic.isBookmarked.toggle()
                        HapticManager.shared.impact(style: .light)
                    }
                } label: {
                    Image(systemName: topic.isBookmarked ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(topic.isBookmarked ? .yellow : .white.opacity(0.25))
                        .scaleEffect(topic.isBookmarked ? 1.1 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.5), value: topic.isBookmarked)
                }
                .buttonStyle(.plain)
                .padding(.trailing, 4)

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white.opacity(0.2))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
        }
        .background(
            ZStack {
                Color(red: 0.09, green: 0.09, blue: 0.13)
                if topic.isBookmarked {
                    LinearGradient(
                        colors: [Color.yellow.opacity(0.06), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    topic.isBookmarked ? Color.yellow.opacity(0.25) : Color.white.opacity(0.07),
                    lineWidth: 1
                )
        )
        .shadow(color: topic.isBookmarked ? Color.yellow.opacity(0.12) : topic.difficulty.color.opacity(0.1), radius: 8, x: 0, y: 3)
        .animation(.easeInOut(duration: 0.2), value: topic.isBookmarked)
    }
}

// MARK: - Edit Concept Sheet

struct EditConceptSheet: View {
    @Environment(\.dismiss) private var dismiss
    let concept: Concept
    @Binding var name: String

    private let signatureViolet = Color(red: 0.35, green: 0.40, blue: 0.82)

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.05, blue: 0.08).ignoresSafeArea()

                VStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("CONCEPT NAME")
                            .font(.caption2.weight(.black))
                            .foregroundColor(signatureViolet)
                            .kerning(0.8)

                        TextField("Concept name", text: $name)
                            .font(.title3.weight(.bold))
                            .foregroundColor(.white)
                            .padding(16)
                            .background(Color.white.opacity(0.06))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(signatureViolet.opacity(0.35), lineWidth: 1)
                            )
                    }

                    Spacer()
                }
                .padding(24)
                .padding(.top, 8)
            }
            .navigationTitle("Edit Concept")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.white.opacity(0.6))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty {
                            concept.title = trimmed
                            HapticManager.shared.impact(style: .medium)
                        }
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .foregroundColor(signatureViolet)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDetents([.height(240)])
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Edit Topic Sheet

struct EditTopicSheet: View {
    @Environment(\.dismiss) private var dismiss
    let topic: Topic

    @State private var title: String = ""
    @State private var question: String = ""
    @State private var quickHint: String = ""
    @State private var difficulty: Difficulty = .medium

    private let signatureViolet = Color(red: 0.35, green: 0.40, blue: 0.82)

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !quickHint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.05, blue: 0.08).ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        editField(label: "TOPIC TITLE", icon: "textformat.abc", text: $title)
                        editField(label: "RECALL QUESTION", icon: "questionmark.bubble", text: $question, lineLimit: 3)
                        editField(label: "QUICK HINT", icon: "lightbulb", text: $quickHint, lineLimit: 2)
                        difficultyPicker
                        solutionsSummary
                    }
                    .padding(24)
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Edit Topic")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.white.opacity(0.6))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        topic.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        topic.question = question.trimmingCharacters(in: .whitespacesAndNewlines)
                        topic.quickHint = quickHint.trimmingCharacters(in: .whitespacesAndNewlines)
                        topic.difficultyRaw = difficulty.rawValue
                        HapticManager.shared.impact(style: .medium)
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .foregroundColor(signatureViolet)
                    .disabled(!canSave)
                }
            }
        }
        .onAppear {
            title = topic.title
            question = topic.question
            quickHint = topic.quickHint
            difficulty = topic.difficulty
        }
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.dark)
    }

    // MARK: Difficulty Picker (extracted for type-checker)
    private var difficultyPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "dial.medium")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(signatureViolet)
                Text("DIFFICULTY")
                    .font(.caption2.weight(.black))
                    .foregroundColor(signatureViolet)
                    .kerning(0.8)
            }

            HStack(spacing: 10) {
                ForEach(Difficulty.allCases, id: \.self) { level in
                    Button {
                        difficulty = level
                        HapticManager.shared.impact(style: .light)
                    } label: {
                        Text(level.rawValue.capitalized)
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(difficulty == level ? .white : .white.opacity(0.4))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                difficulty == level
                                    ? level.color.opacity(0.25)
                                    : Color.white.opacity(0.04)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(
                                        difficulty == level ? level.color.opacity(0.5) : Color.white.opacity(0.08),
                                        lineWidth: 1
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: Solutions Summary (extracted for type-checker)
    private var solutionsSummary: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "checkmark.seal")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(signatureViolet)
                Text("MODEL SOLUTIONS")
                    .font(.caption2.weight(.black))
                    .foregroundColor(signatureViolet)
                    .kerning(0.8)
            }

            let textCount = topic.solutions.filter { $0.type == .text }.count
            let imageCount = topic.solutions.filter { $0.type == .image }.count
            let voiceCount = topic.solutions.filter { $0.type == .voice }.count
            let parts = [
                textCount > 0 ? "\(textCount) text" : nil,
                imageCount > 0 ? "\(imageCount) image" : nil,
                voiceCount > 0 ? "\(voiceCount) voice" : nil
            ].compactMap { $0 }

            Text(parts.isEmpty ? "No solutions attached" : parts.joined(separator: " · "))
                .font(.subheadline.weight(.medium))
                .foregroundColor(.white.opacity(0.5))
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        }
    }

    @ViewBuilder
    private func editField(label: String, icon: String, text: Binding<String>, lineLimit: Int = 1) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption2.weight(.bold))
                    .foregroundColor(signatureViolet)
                Text(label)
                    .font(.caption2.weight(.black))
                    .foregroundColor(signatureViolet)
                    .kerning(0.8)
            }

            TextField(label.capitalized, text: text, axis: lineLimit > 1 ? .vertical : .horizontal)
                .lineLimit(lineLimit > 1 ? lineLimit...lineLimit * 2 : 1...1)
                .font(.body.weight(.medium))
                .foregroundColor(.white)
                .padding(14)
                .background(Color.white.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(signatureViolet.opacity(0.25), lineWidth: 1)
                )
        }
    }
}
