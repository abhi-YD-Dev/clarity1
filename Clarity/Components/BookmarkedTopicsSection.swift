import SwiftUI
import SwiftData

struct BookmarkedTopicsSection: View {
    @Query(filter: #Predicate<Topic> { $0.isBookmarked == true },
           sort: \Topic.title)
    private var bookmarkedTopics: [Topic]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            HStack(alignment: .firstTextBaseline) {
                Text("Bookmarked")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                if !bookmarkedTopics.isEmpty {
                    NavigationLink(destination: BookmarkedTopicsView()) {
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

            VStack(spacing: 10) {
                if bookmarkedTopics.isEmpty {
                    BookmarkedEmptyRow()
                } else {
                    ForEach(bookmarkedTopics.prefix(3)) { topic in
                        NavigationLink(destination: TestWizardView(topic: topic)) {
                            TopicRowCard(topic: topic)
                        }
                        .buttonStyle(.plain)
                        .simultaneousGesture(TapGesture().onEnded {
                            HapticManager.shared.impact(style: .light)
                        })
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}


private struct BookmarkedEmptyRow: View {
    var body: some View {
        NavigationLink(destination: LibraryView()) {
            HStack(spacing: 12) {
                Image(systemName: "bookmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.yellow.opacity(0.5))
                    .frame(width: 24, height: 24)
                
                Text("No bookmarks yet. Tap to browse.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.4))
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(white: 0.12, opacity: 0.6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
        .simultaneousGesture(TapGesture().onEnded {
            HapticManager.shared.impact(style: .light)
        })
    }
}
