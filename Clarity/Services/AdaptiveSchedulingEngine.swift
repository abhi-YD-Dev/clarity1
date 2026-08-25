

import Foundation

/// One topic's current position in the review schedule, derived entirely from its
/// most recent attempt. No persisted state — recomputed live from Attempt history,
/// so there's no SwiftData migration risk.
struct ScheduledTopic: Identifiable {
    let id: UUID
    let topic: Topic
    let lastAttemptDate: Date
    let lastGap: Int
    let lastZone: TestZone
    let intervalDays: Int

    var dueDate: Date {
        Calendar.current.date(byAdding: .day, value: intervalDays, to: lastAttemptDate) ?? lastAttemptDate
    }

    var daysOverdue: Int {
        max(0, Calendar.current.dateComponents([.day], from: dueDate, to: .now).day ?? 0)
    }

    var isDue: Bool { dueDate <= .now }
}


/// Confidence-driven review scheduling: overconfident topics are pulled forward onto a
/// short interval, well-calibrated topics get the standard interval, and underconfident
/// topics get pushed back since drilling something you already know wastes a review slot.
enum AdaptiveSchedulingEngine {

    /// Builds one ScheduledTopic per topic that has at least one attempt, using each
    /// topic's most recent attempt to set its current interval.
    static func schedule(attempts: [Attempt], topics: [Topic]) -> [ScheduledTopic] {
        var seenTopicIDs = Set<UUID>()
        var result: [ScheduledTopic] = []

        // `attempts` is expected sorted newest-first (HomeView's @Query already does this),
        // so the first attempt seen per topicID is that topic's most recent attempt.
        for attempt in attempts {
            guard !seenTopicIDs.contains(attempt.topicID) else { continue }
            guard let topic = topics.first(where: { $0.id == attempt.topicID }) else { continue }
            seenTopicIDs.insert(attempt.topicID)

            let gap = attempt.calibrationGap
            result.append(ScheduledTopic(
                id: topic.id,
                topic: topic,
                lastAttemptDate: attempt.date,
                lastGap: gap,
                lastZone: attempt.zone,
                intervalDays: intervalDays(forGap: gap)
            ))
        }
        return result
    }

    /// Topics that are due right now, most-overdue first. `limit` keeps this usable both
    /// for a small Home carousel and later for the Daily Drill's question pool.
    static func dueTopics(attempts: [Attempt], topics: [Topic], limit: Int = 6) -> [ScheduledTopic] {
        Array(
            schedule(attempts: attempts, topics: topics)
                .filter { $0.isDue }
                .sorted { $0.daysOverdue > $1.daysOverdue }
                .prefix(limit)
        )
    }

    /// Tiered interval, in days, based on the last attempt's calibration gap.
    /// Severely overconfident -> resurface almost immediately.
    /// Zone of Clarity -> standard maintenance interval.
    /// Severely underconfident -> push far back, no need to over-drill something you know.
    static func intervalDays(forGap gap: Int) -> Int {
        if gap < -25 { return 1 }
        if gap < -10 { return 3 }
        if gap <= 10 { return 7 }
        if gap <= 25 { return 10 }
        return 14
    }
}
