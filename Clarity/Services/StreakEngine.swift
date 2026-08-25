
import Foundation

/// Computes the user's current "well-calibrated day" streak — a calendar-day-based
/// habit metric. This is deliberately a different metric from ProgressViewTab's
/// existing `bestStreak`, which counts consecutive well-calibrated ATTEMPTS (which
/// could all happen in one sitting), not distinct days.
enum StreakEngine {

    /// A day counts as "good" if it has at least one attempt with |gap| <= 10,
    /// and "bad" if it has attempts but none were well-calibrated. Days with no
    /// attempts at all are neutral: they don't extend the streak, but they also
    /// don't break it on their own — only two consecutive fully-miscalibrated
    /// days end the streak, so simply not opening the app one day isn't punished
    /// the way a typical all-or-nothing streak would be.
    static func currentStreak(attempts: [Attempt]) -> (streak: Int, isOnGraceDay: Bool) {
        guard !attempts.isEmpty else { return (0, false) }
        let calendar = Calendar.current

        let grouped = Dictionary(grouping: attempts) { calendar.startOfDay(for: $0.date) }
        var dayIsBad: [Date: Bool] = [:]
        for (day, dayAttempts) in grouped {
            dayIsBad[day] = dayAttempts.allSatisfy { abs($0.calibrationGap) > 10 }
        }

        let earliestDay = grouped.keys.min() ?? calendar.startOfDay(for: .now)
        let today = calendar.startOfDay(for: .now)

        var streak = 0
        var isOnGraceDay = false
        var cursor = earliestDay

        while cursor <= today {
            if let isBad = dayIsBad[cursor] {
                if isBad {
                    if isOnGraceDay {
                        streak = 0
                        isOnGraceDay = false
                    } else {
                        isOnGraceDay = true
                    }
                } else {
                    streak += 1
                    isOnGraceDay = false
                }
            } else {
                isOnGraceDay = false   // a blank day doesn't chain two bad days together
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }
        return (streak, isOnGraceDay)
    }

    enum DayStatus {
        case active
        case grace
        case empty
        case future
    }

    static func currentWeekStatus(attempts: [Attempt]) -> [DayStatus] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        
        guard !attempts.isEmpty else {
            return Array(repeating: .empty, count: 7)
        }
        
        let grouped = Dictionary(grouping: attempts) { calendar.startOfDay(for: $0.date) }
        var dayIsBad: [Date: Bool] = [:]
        for (day, dayAttempts) in grouped {
            dayIsBad[day] = dayAttempts.allSatisfy { abs($0.calibrationGap) > 10 }
        }
        
        let earliestDay = grouped.keys.min() ?? today
        
        var streak = 0
        var isOnGraceDay = false
        var cursor = earliestDay
        var history: [Date: DayStatus] = [:]
        
        while cursor <= today {
            if let isBad = dayIsBad[cursor] {
                if isBad {
                    if isOnGraceDay {
                        streak = 0
                        isOnGraceDay = false
                        history[cursor] = .empty
                    } else {
                        isOnGraceDay = true
                        history[cursor] = .grace
                    }
                } else {
                    streak += 1
                    isOnGraceDay = false
                    history[cursor] = .active
                }
            } else {
                isOnGraceDay = false
                if streak > 0 {
                    history[cursor] = .grace
                } else {
                    history[cursor] = .empty
                }
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }
        
        var weekStatuses: [DayStatus] = []
        for i in (0..<7).reversed() {
            if let day = calendar.date(byAdding: .day, value: -i, to: today) {
                weekStatuses.append(history[day] ?? .empty)
            }
        }
        
        return weekStatuses
    }
}
