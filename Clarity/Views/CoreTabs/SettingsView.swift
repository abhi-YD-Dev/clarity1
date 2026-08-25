// SettingsView.swift
// Clarity
// Settings tab — Data management, about, support.

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allConcepts: [Concept]
    @Query private var allAttempts: [Attempt]

    // Confirmation dialogs
    @State private var showDeleteAttempts    = false
    @State private var showDeleteOptional   = false
    @State private var showDeleteAll        = false

    // Toast feedback
    @State private var toastMessage: String? = nil

    private var optionalConcepts: [Concept] { allConcepts.filter { !$0.isCustom } }
    private var customConcepts:   [Concept] { allConcepts.filter {  $0.isCustom } }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 28) {


                        // ── Data Overview ─────────────────────────
                        dataOverviewSection

                        // ── Data Management ───────────────────────
                        dataManagementSection

                        // ── About ─────────────────────────────────
                        aboutSection

                        Spacer(minLength: 40)
                    }
                    .padding(.bottom, 100)
                }

                // ── Toast ─────────────────────────────────────────
                if let msg = toastMessage {
                    VStack {
                        Spacer()
                        Text(msg)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.black)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(Color.white)
                            .clipShape(Capsule())
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 4)
                            .padding(.bottom, 110)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        // MARK: Confirmation dialogs
        .alert(
            "Delete All Progress?",
            isPresented: $showDeleteAttempts
        ) {
            Button("Cancel", role: .cancel) { }
            Button("Delete \(allAttempts.count) Attempts", role: .destructive) {
                deleteAttempts()
            }
        } message: {
            Text("Your topics and concepts stay. Only your session history and scores will be removed.")
        }
        .alert(
            "Remove Optional Topics?",
            isPresented: $showDeleteOptional
        ) {
            Button("Cancel", role: .cancel) { }
            Button("Remove \(optionalConcepts.count) Concept\(optionalConcepts.count == 1 ? "" : "s")", role: .destructive) {
                deleteOptionalConcepts()
            }
        } message: {
            Text("This removes the built-in sample concepts and all their topics. Your custom content is untouched.")
        }
        .alert(
            "Delete Everything?",
            isPresented: $showDeleteAll
        ) {
            Button("Cancel", role: .cancel) { }
            Button("Delete All Data", role: .destructive) {
                deleteAllData()
            }
        } message: {
            Text("This permanently removes all concepts, topics, attempts, and bookmarks. The app will return to its first-launch state.")
        }
    }

    // MARK: - Data Overview

    private var dataOverviewSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("OVERVIEW")

            HStack(spacing: 12) {
                overviewStat(
                    value: "\(allConcepts.count)",
                    label: "Concepts",
                    icon: "folder.fill",
                    color: .cyan
                )
                overviewStat(
                    value: "\(allConcepts.flatMap { $0.topics }.count)",
                    label: "Topics",
                    icon: "doc.text.fill",
                    color: .purple
                )
                overviewStat(
                    value: "\(allAttempts.count)",
                    label: "Attempts",
                    icon: "checkmark.circle.fill",
                    color: Color(red: 0.3, green: 0.9, blue: 0.6)
                )
            }
            .padding(.horizontal)
        }
    }

    private func overviewStat(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(color)
                .shadow(color: color.opacity(0.8), radius: 8, x: 0, y: 0)
                .padding(.bottom, 4)
            Text(value)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(.white)
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(white: 0.1, opacity: 0.8)) // Dark frosted glass
                
                // Subtle glow behind the box
                Ellipse()
                    .fill(color.opacity(0.15))
                    .blur(radius: 30)
                    .frame(width: 80, height: 80)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
        )
    }

    // MARK: - Data Management

    private var glassDivider: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [Color.white.opacity(0.0), Color.white.opacity(0.1), Color.white.opacity(0.0)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 1)
            .padding(.leading, 58)
    }

    private var dataManagementSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("DATA MANAGEMENT")

            VStack(spacing: 0) {
                // Delete attempts
                settingsRow(
                    icon: "clock.arrow.circlepath",
                    iconColor: .orange,
                    title: "Clear Attempt History",
                    subtitle: "\(allAttempts.count) session\(allAttempts.count == 1 ? "" : "s") · Topics and concepts stay",
                    disabled: allAttempts.isEmpty
                ) {
                    showDeleteAttempts = true
                    HapticManager.shared.impact(style: .medium)
                }

                glassDivider

                // Delete optional concepts
                if !optionalConcepts.isEmpty {
                    settingsRow(
                        icon: "doc.fill",
                        iconColor: .cyan,
                        title: "Remove Optional Topics",
                        subtitle: "\(optionalConcepts.count) built-in concept\(optionalConcepts.count == 1 ? "" : "s") · Custom content stays",
                        disabled: false
                    ) {
                        showDeleteOptional = true
                        HapticManager.shared.impact(style: .medium)
                    }

                    glassDivider
                }

                // Delete everything
                settingsRow(
                    icon: "trash.fill",
                    iconColor: .red,
                    title: "Delete All Data",
                    subtitle: "Removes everything · Cannot be undone",
                    disabled: allConcepts.isEmpty && allAttempts.isEmpty,
                    destructive: true
                ) {
                    showDeleteAll = true
                    HapticManager.shared.impact(style: .heavy)
                }
            }
            .background(Color(white: 0.1, opacity: 0.8))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
            )
            .padding(.horizontal)
        }
    }

    // MARK: - About

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("ABOUT")

            VStack(spacing: 0) {
                // What is Clarity
                NavigationLink(destination: AboutClarityView()) {
                    HStack(spacing: 16) {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.cyan)
                            .shadow(color: .cyan.opacity(0.8), radius: 6, x: 0, y: 0)
                            .frame(width: 32, height: 32)
                            
                        Text("What is Clarity?")
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white.opacity(0.2))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                }
                .buttonStyle(.plain)

                glassDivider

                // Version
                infoRow(
                    icon: "app.badge.fill",
                    iconColor: .purple,
                    title: "Version",
                    value: appVersion
                )

                glassDivider

                // Built with
                infoRow(
                    icon: "apple.intelligence",
                    iconColor: Color(red: 0.3, green: 0.9, blue: 0.6),
                    title: "AI",
                    value: "Apple Intelligence"
                )
            }
            .background(Color(white: 0.1, opacity: 0.8))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
            )
            .padding(.horizontal)
        }
    }

    // MARK: - Reusable Row Components

    private func settingsRow(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String,
        disabled: Bool,
        destructive: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(iconColor)
                    .shadow(color: iconColor.opacity(0.8), radius: 6, x: 0, y: 0)
                    .frame(width: 32, height: 32)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(
                            disabled ? .white.opacity(0.25)
                            : destructive ? .red
                            : .white
                        )
                        .shadow(color: destructive ? .red.opacity(0.5) : .clear, radius: 4, x: 0, y: 0)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.white.opacity(disabled ? 0.15 : 0.4))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white.opacity(disabled ? 0.1 : 0.2))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
        .buttonStyle(.plain)
        .disabled(disabled)
    }

    private func infoRow(icon: String, iconColor: Color, title: String, value: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(iconColor)
                .shadow(color: iconColor.opacity(0.8), radius: 6, x: 0, y: 0)
                .frame(width: 32, height: 32)
                
            Text(title)
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(.white)
            Spacer()
            Text(value)
                .font(.callout)
                .fontWeight(.medium)
                .foregroundColor(title == "AI" ? .cyan.opacity(0.8) : .white.opacity(0.4))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
    }

    private func sectionHeader(_ label: String) -> some View {
        Text(label)
            .font(.caption)
            .fontWeight(.bold)
            .foregroundColor(.white.opacity(0.3))
            .kerning(0.8)
            .padding(.horizontal)
    }

    // MARK: - Delete Actions

    private func deleteAttempts() {
        let count = allAttempts.count
        allAttempts.forEach { modelContext.delete($0) }
        try? modelContext.save()
        showToast("\(count) attempt\(count == 1 ? "" : "s") deleted.")
    }

    private func deleteOptionalConcepts() {
        let count = optionalConcepts.count
        optionalConcepts.forEach { modelContext.delete($0) }
        try? modelContext.save()
        showToast("\(count) optional concept\(count == 1 ? "" : "s") removed.")
    }

    private func deleteAllData() {
        allConcepts.forEach { modelContext.delete($0) }
        allAttempts.forEach { modelContext.delete($0) }
        try? modelContext.save()
        showToast("All data deleted.")
    }

    private func showToast(_ message: String) {
        withAnimation(.spring(response: 0.4)) { toastMessage = message }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation(.easeOut(duration: 0.3)) { toastMessage = nil }
        }
    }
}
