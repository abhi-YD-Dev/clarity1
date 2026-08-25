import SwiftUI
import SwiftData

enum TopicSortOption: String, CaseIterable {
    case recentAdded = "Recent Added"
    case optional    = "Optional"
    case custom      = "Custom"

    var icon: String {
        switch self {
        case .recentAdded: return "clock"
        case .optional:    return "book.pages.fill"
        case .custom:      return "person.badge.plus"
        }
    }
}

struct FeaturedTopicsSection: View {
    let allTopics: [Topic]
    @Query private var allConcepts: [Concept]
    
    @State private var showingQuickCreate = false
    
    // Hardcoded to recent added for the display logic, but you can keep the enum if needed internally
    private var displayedTopics: [Topic] {
        Array(allTopics.prefix(5)) // Show a few in the carousel
    }
    
    // We alternate these for visual variety in the 3D icons
    let cardIcons: [String] = ["float_brain", "float_ring", "float_star", "float_target"]
    
    private func conceptFor(_ topic: Topic) -> Concept? {
        allConcepts.first { $0.topics.contains(where: { $0.id == topic.id }) }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            HStack(alignment: .firstTextBaseline) {
                Text("Suggested Topics")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                if allTopics.count > 0 {
                    NavigationLink(destination: AllSuggestedTopicsView(
                        allTopics: allTopics,
                        allConcepts: allConcepts
                    )) {
                        HStack(spacing: 3) {
                            Text("View All")
                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .bold))
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white.opacity(0.5))
                    }
                    .buttonStyle(.plain)
                    .simultaneousGesture(TapGesture().onEnded {
                        HapticManager.shared.impact(style: .light)
                    })
                }
            }
            .padding(.horizontal)
            
            if displayedTopics.isEmpty {
                emptyState
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(Array(displayedTopics.enumerated()), id: \.element.id) { index, topic in
                            NavigationLink(destination: TestWizardView(topic: topic)) {
                                SuggestedTopicCard(
                                    topic: topic,
                                    iconImage: cardIcons[index % cardIcons.count]
                                )
                            }
                            .buttonStyle(.plain)
                            .simultaneousGesture(TapGesture().onEnded {
                                HapticManager.shared.impact(style: .light)
                            })
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .sheet(isPresented: $showingQuickCreate) {
            QuickCreateFlowView()
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.cyan)
                    .padding(.top, 1)
                
                Text("\(Text("Create a concept").font(.system(.subheadline, weight: .bold)).foregroundColor(.white)) or \(Text("pick a concept from the Library").font(.system(.subheadline, weight: .bold)).foregroundColor(.cyan)) to create a custom topic.")
                    .font(.system(.subheadline, weight: .medium))
                    .foregroundColor(.white.opacity(0.4))
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(4)
                
                Spacer(minLength: 0)
            }
            .padding(16)
            .background(Color.cyan.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.cyan.opacity(0.18), lineWidth: 1)
            )
            .padding(.horizontal)
            
            Button {
                showingQuickCreate = true
            } label: {
                Text("Build Knowledge")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.cyan)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
            .padding(.horizontal)
            .padding(.top, 4)
        }
    }
}

private struct SuggestedTopicCard: View {
    let topic: Topic
    let iconImage: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            Text(topic.title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .padding(.trailing, 60)
            
            Spacer()
            
            HStack(spacing: 6) {
                Circle()
                    .fill(topic.difficulty.color)
                    .frame(width: 8, height: 8)
                    .shadow(color: topic.difficulty.color.opacity(0.8), radius: 4, x: 0, y: 0)
                
                Text(topic.difficultyRaw.capitalized)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white.opacity(0.5))
            }
        }
        .padding(20)
        .frame(width: 240, height: 160, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(white: 0.12, opacity: 0.6))
        )
        .overlay(
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
                
                // Indigo Button
                ZStack {
                    Circle()
                        .fill(Color(red: 0.35, green: 0.40, blue: 0.82))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                }
                .shadow(color: Color(red: 0.35, green: 0.40, blue: 0.82).opacity(0.5), radius: 8, x: 0, y: 4)
                .padding(16)
            }
        )
        .overlay(
            // 3D Glass Icon in Top Right (Breaking the frame)
            Image(iconImage)
                .resizable()
                .scaledToFit()
                .frame(width: 140, height: 140)
                .blendMode(.screen)
                .offset(x: 20, y: -40)
            , alignment: .topTrailing
        )
    }
}
