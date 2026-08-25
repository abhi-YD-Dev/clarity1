import SwiftUI
import SwiftData

struct BookmarkedTopicsView: View {
    @Query(filter: #Predicate<Topic> { $0.isBookmarked == true },
           sort: \Topic.title)
    private var bookmarkedTopics: [Topic]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(bookmarkedTopics) { topic in
                        NavigationLink(destination: TestWizardView(topic: topic)) {
                            TopicRowCard(topic: topic)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 16)
            }
        }
        .navigationTitle("Bookmarked")
        .navigationBarTitleDisplayMode(.large)
    }
}
