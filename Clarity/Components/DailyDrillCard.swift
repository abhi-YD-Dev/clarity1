
import SwiftUI

struct DailyDrillCard: View {
    let attempts: [Attempt]
    let topics: [Topic]

    @State private var isPresentingDrill = false

    /// Pulled directly from the scheduling engine — worst calibration gaps first,
    /// not random. If nothing is due, the drill has nothing to offer today.
    private var drillTopics: [Topic] {
        AdaptiveSchedulingEngine.dueTopics(attempts: attempts, topics: topics, limit: 3).map { $0.topic }
    }

    private var streakData: (streak: Int, isOnGraceDay: Bool) {
        StreakEngine.currentStreak(attempts: attempts)
    }

    private var streak: Int { streakData.streak }
    private var isOnGraceDay: Bool { streakData.isOnGraceDay }

    var body: some View {
        Button {
            guard !drillTopics.isEmpty else { return }
            isPresentingDrill = true
        } label: {
            content
        }
        .buttonStyle(.plain)
        .disabled(drillTopics.isEmpty)
        .fullScreenCover(isPresented: $isPresentingDrill) {
            DailyDrillView(drillTopics: drillTopics)
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            // Top Section (Horizontal Split)
            HStack(spacing: 16) {
                // Left: Recessed glass well with flame
                ZStack {
                    Circle()
                        .fill(Color(white: 0.08)) // Deep recess
                        .frame(width: 56, height: 56)
                        .overlay(
                            Circle()
                                .stroke(Color.black.opacity(0.8), lineWidth: 4)
                                .shadow(color: .white.opacity(0.1), radius: 2, x: -1, y: -1)
                                .clipShape(Circle())
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                    
                    if streak > 0 {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.orange)
                            .shadow(color: .orange.opacity(0.8), radius: 8, x: 0, y: 0)
                    } else {
                        Image(systemName: "flame")
                            .font(.system(size: 26, weight: .regular))
                            .foregroundColor(.white.opacity(0.2))
                    }
                }
                
                // Right: Streak Number and Label
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(streak)")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(streak > 0 ? .white : .white.opacity(0.5))
                        .shadow(color: streak > 0 ? .white.opacity(0.3) : .clear, radius: 4, x: 0, y: 0)
                    
                    Text("Day Streak")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white.opacity(0.4))
                }
                
                Spacer(minLength: 0)
            }
            
            Spacer()
            
            // Bottom Section (7-Day Matrix)
            HStack(spacing: 6) {
                let weekStatus = StreakEngine.currentWeekStatus(attempts: attempts)
                ForEach(0..<7, id: \.self) { index in
                    let status = weekStatus[index]
                    Capsule()
                        .fill(pillColor(for: status))
                        .frame(height: 6)
                        .frame(maxWidth: .infinity)
                        .overlay(
                            Capsule()
                                .stroke(Color.white.opacity(0.1), lineWidth: status == .empty || status == .future ? 1 : 0)
                        )
                        .shadow(color: pillShadowColor(for: status), radius: 4, x: 0, y: 0)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(16)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(white: 0.1, opacity: 0.8)) // Dark frosted base
                
                // Subtle inner glow/caustic
                if streak > 0 {
                    Ellipse()
                        .fill(Color.orange.opacity(0.15))
                        .blur(radius: 30)
                        .frame(width: 80, height: 80)
                        .offset(x: -40, y: -40)
                }
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    private func pillColor(for status: StreakEngine.DayStatus) -> Color {
        switch status {
        case .active: return .orange
        case .grace: return Color(red: 1.0, green: 0.6, blue: 0.0) // Amber
        case .empty, .future: return Color.white.opacity(0.05) // Dark socket
        }
    }
    
    private func pillShadowColor(for status: StreakEngine.DayStatus) -> Color {
        switch status {
        case .active: return .orange.opacity(0.8)
        case .grace: return Color(red: 1.0, green: 0.6, blue: 0.0).opacity(0.5)
        case .empty, .future: return .clear
        }
    }
}
