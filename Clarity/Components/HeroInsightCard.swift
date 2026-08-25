import SwiftUI
import SwiftData

struct HeroInsightCard: View {
    let recentAttempts: [Attempt]

    private var avgGap: Int {
        guard !recentAttempts.isEmpty else { return 0 }
        return recentAttempts.map { $0.calibrationGap }.reduce(0, +) / recentAttempts.count
    }

    private var statusColor: Color {
        if recentAttempts.isEmpty { return .white.opacity(0.5) }
        let gap = avgGap
        if abs(gap) <= 10 { return .green }
        if gap > 10 { return .cyan }
        return .orange
    }

    private var statusLabel: String {
        if recentAttempts.isEmpty { return "Start Testing" }
        let gap = avgGap
        if abs(gap) <= 10 { return "Well Calibrated" }
        if gap > 10 { return "Underconfident" }
        return "Overconfident"
    }
    
    private var iconName: String {
        let gap = avgGap
        if abs(gap) <= 10 { return "checkmark" }
        if gap > 10 { return "arrow.up.right" }
        return "arrow.down.right"
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(Color(white: 0.08)) // Recessed well for consistency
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
                
                Image(systemName: iconName)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(statusColor)
                    .shadow(color: statusColor.opacity(0.8), radius: 8, x: 0, y: 0)
            }
            .padding(.bottom, 12)

            Text(recentAttempts.isEmpty ? "--" : "\(avgGap > 0 ? "+" : "")\(avgGap)%")
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(.white)
                .shadow(color: .white.opacity(0.2), radius: 4, x: 0, y: 0)
            
            Text(statusLabel)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(statusColor)
                .shadow(color: statusColor.opacity(0.4), radius: 4, x: 0, y: 0)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(16)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(white: 0.1, opacity: 0.8)) // Dark frosted base
                
                // Subtle glow behind the whole card
                if !recentAttempts.isEmpty {
                    Ellipse()
                        .fill(statusColor.opacity(0.1))
                        .blur(radius: 30)
                        .frame(width: 100, height: 100)
                        .offset(x: 40, y: 40)
                }
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
