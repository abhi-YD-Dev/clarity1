import SwiftUI

private struct WeakSpotEntry: Identifiable {
    let id: UUID
    let topic: Topic
    let gap: Int
    let zone: TestZone
    let lastAccuracy: Int
    let lastConfidence: Int
}

struct WeakSpotRadarSection: View {
    let attempts: [Attempt]
    let topics: [Topic]

    private func severity(_ entry: WeakSpotEntry) -> Int {
        entry.zone == .overconfident ? abs(entry.gap) * 2 : abs(entry.gap)
    }

    private var weakSpots: [WeakSpotEntry] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -14, to: .now) ?? .distantPast
        var seenTopicIDs = Set<UUID>()
        var entries: [WeakSpotEntry] = []

        for attempt in attempts where attempt.date >= cutoff {
            guard !seenTopicIDs.contains(attempt.topicID) else { continue }
            guard let topic = topics.first(where: { $0.id == attempt.topicID }) else { continue }
            seenTopicIDs.insert(attempt.topicID)

            let gap = attempt.calibrationGap
            guard abs(gap) > 10 else { continue }

            entries.append(WeakSpotEntry(
                id: topic.id, topic: topic, gap: gap, zone: attempt.zone,
                lastAccuracy: attempt.actualAccuracy, lastConfidence: attempt.confidenceLevel
            ))
        }

        return Array(entries.sorted { severity($0) > severity($1) }.prefix(3))
    }

    var body: some View {
        if !weakSpots.isEmpty {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Weak Spot Radar")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(weakSpots) { entry in
                            WeakSpotCard(entry: entry)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

private struct WeakSpotCard: View {
    let entry: WeakSpotEntry

    private var message: String {
        switch entry.zone {
        case .overconfident:
            return "You predicted \(entry.lastConfidence)% but scored \(entry.lastAccuracy)%."
        case .underconfident:
            return "You predicted \(entry.lastConfidence)% but scored \(entry.lastAccuracy)%."
        case .zoneOfClarity:
            return ""
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            HStack(alignment: .top, spacing: 12) {
                // 3D Amber Warning Triangle
                ZStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.orange)
                        .shadow(color: .orange.opacity(0.8), radius: 8, x: 0, y: 0)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.topic.title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                    
                    Text(entry.zone == .overconfident ? "Overconfident" : "Underconfident")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.orange)
                }
                
                Spacer()
            }
            
            Spacer()
            
            HStack {
                Text(message)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                    .lineLimit(2)
                
                Spacer(minLength: 12)
                
                NavigationLink(destination: TestWizardView(topic: entry.topic)) {
                    Text("Retest")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color(red: 0.35, green: 0.40, blue: 0.82)) // Indigo
                        .clipShape(Capsule())
                        .shadow(color: Color(red: 0.35, green: 0.40, blue: 0.82).opacity(0.6), radius: 6, x: 0, y: 3)
                }
                .buttonStyle(.plain)
                .simultaneousGesture(TapGesture().onEnded {
                    HapticManager.shared.impact(style: .medium)
                })
            }
        }
        .padding(20)
        .frame(width: 300, height: 160, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(white: 0.1, opacity: 0.8)) // Dark frosted base
                
                // Beautiful ethereal orange light leak
                Ellipse()
                    .fill(Color.orange.opacity(0.4))
                    .blur(radius: 40)
                    .frame(width: 140, height: 140)
                    .offset(x: 100, y: -60)
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
