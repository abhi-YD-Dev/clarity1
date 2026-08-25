import SwiftUI
import SwiftData

struct AllSuggestedTopicsView: View {
    let allTopics: [Topic]
    let allConcepts: [Concept]
    init(allTopics: [Topic], allConcepts: [Concept]) {
        self.allTopics = allTopics
        self.allConcepts = allConcepts
    }
    
    private func conceptFor(_ topic: Topic) -> Concept? {
        allConcepts.first { $0.topics.contains(where: { $0.id == topic.id }) }
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(allTopics) { topic in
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
        .navigationTitle("All Topics")
        .navigationBarTitleDisplayMode(.large)
    }
}


