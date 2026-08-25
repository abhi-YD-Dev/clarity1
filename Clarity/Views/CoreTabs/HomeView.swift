//
//  HomeView.swift
//  Clarity
//
//  Created by Abhinav Yadav on 20/02/26.
//


import SwiftUI
import SwiftData
import Charts

struct HomeView: View {
    @Query(sort: \Attempt.date, order: .reverse) private var allAttempts: [Attempt]
    @Query private var allTopics: [Topic]
    @AppStorage("userName") private var userName = ""

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {

                    greeting

                    if allAttempts.isEmpty {
                        FirstTimeHomeContent(allTopics: allTopics)
                    } else {
                        // Top Row Bento Box
                        HStack(spacing: 16) {
                            DailyDrillCard(attempts: allAttempts, topics: allTopics)
                            HeroInsightCard(recentAttempts: allAttempts)
                        }
                        .padding(.horizontal)
                        .frame(height: 160)

                        WeakSpotRadarSection(attempts: allAttempts, topics: allTopics)
                        
                        // Currently skipping DueForReviewSection to focus on Bento Grid
                        // DueForReviewSection(attempts: allAttempts, topics: allTopics)

                        JumpBackInCarousel(attempts: allAttempts, topics: allTopics)

                        if !allTopics.isEmpty {
                            FeaturedTopicsSection(allTopics: allTopics)
                        }

                        BookmarkedTopicsSection()
                    }
                }
                .padding(.bottom, 40)
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Clarity")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var greeting: some View {
        HStack {
            Text(allAttempts.isEmpty ? "Welcome, \(userName.isEmpty ? "User" : userName)" : "Welcome back, \(userName.isEmpty ? "User" : userName)")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white.opacity(0.9))
            
            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 4)
        .animation(.easeInOut(duration: 0.3), value: allAttempts.isEmpty)
    }
}



struct JumpBackInCarousel: View {
    let attempts: [Attempt]
    let topics: [Topic]

    private var recentUniqueTopics: [(topic: Topic, lastScore: Int)] {
        var uniqueIDs = Set<UUID>()
        var result: [(Topic, Int)] = []
        for attempt in attempts {
            if !uniqueIDs.contains(attempt.topicID) {
                uniqueIDs.insert(attempt.topicID)
                if let matched = topics.first(where: { $0.id == attempt.topicID }) {
                    result.append((matched, attempt.actualAccuracy))
                }
            }
            if result.count == 20 { break }
        }
        return result
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Jump Back In")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
            }
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(recentUniqueTopics, id: \.topic.id) { item in
                        NavigationLink(destination: TestWizardView(topic: item.topic)) {
                            RecentTopicCard(topic: item.topic, lastScore: item.lastScore)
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
}

