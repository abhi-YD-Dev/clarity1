

import SwiftUI

struct DueForReviewSection: View {
    let attempts: [Attempt]
    let topics: [Topic]

    private var dueTopics: [ScheduledTopic] {
        AdaptiveSchedulingEngine.dueTopics(attempts: attempts, topics: topics)
    }

    var body: some View {
        if !dueTopics.isEmpty {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Due for Review")
                        .font(.system(.title3, weight: .bold))
                        .foregroundColor(.white.opacity(0.9))
                    Spacer()
                    Text("\(dueTopics.count)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white.opacity(0.5))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.white.opacity(0.08))
                        .clipShape(Capsule())
                }
                .padding(.horizontal)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(dueTopics) { scheduled in
                            NavigationLink(destination: TestWizardView(topic: scheduled.topic)) {
                                DueTopicCard(scheduled: scheduled)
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
}

private struct DueTopicCard: View {
    let scheduled: ScheduledTopic

    private var overdueLabel: String {
        scheduled.daysOverdue <= 0 ? "Due today" : "\(scheduled.daysOverdue)d overdue"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                    .font(.title)
                    .foregroundColor(scheduled.lastZone.color)
                Spacer()
                Text(overdueLabel)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(scheduled.lastZone.color)
            }

            Spacer()

            VStack(alignment: .leading, spacing: 4) {
                Text(scheduled.topic.title)
                    .font(.system(.subheadline, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Text(scheduled.lastZone.rawValue)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(scheduled.lastZone.color)
            }
        }
        .frame(width: 160, height: 140)
        .padding(16)
        .background(Color(red: 0.07, green: 0.07, blue: 0.12))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(scheduled.lastZone.color.opacity(0.3), lineWidth: 1)
        )
    }
}
