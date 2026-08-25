
import SwiftUI
import FoundationModels

// MARK: - Color Palette
private extension Color {
    static let violetDeep   = Color(red: 0.42, green: 0.22, blue: 0.90)
    static let violetMid    = Color(red: 0.55, green: 0.30, blue: 0.95)
    static let cyanGlow     = Color(red: 0.15, green: 0.85, blue: 0.95)
    static let cyanMid      = Color(red: 0.10, green: 0.70, blue: 0.85)
    static let amberWarm    = Color(red: 1.00, green: 0.75, blue: 0.20)
    static let cosmicBg     = Color(red: 0.05, green: 0.03, blue: 0.14)
}

// MARK: - Glowing Circular Gauge Shape
private struct GaugeArc: Shape {
    var startAngle: Double
    var endAngle: Double

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        p.addArc(center: center, radius: radius,
                 startAngle: .degrees(startAngle),
                 endAngle: .degrees(endAngle),
                 clockwise: false)
        return p
    }
}

// MARK: - Spatial Gauge Hero Widget
private struct SpatialGaugeWidget: View {
    let confidence: Int
    let aiScore: Int
    let gapPoints: Int

    @State private var outerProgress: CGFloat = 0
    @State private var innerProgress: CGFloat = 0
    @State private var glowPulse = false

    private let outerRadius: CGFloat = 82
    private let innerRadius: CGFloat = 59
    private let lineWidth:   CGFloat = 10

    private var gapColor: Color {
        let gap = abs(gapPoints)
        if gap <= 10 { return Color(red: 0.3, green: 0.85, blue: 0.5) }
        if gap <= 25 { return .amberWarm }
        return Color(red: 0.95, green: 0.38, blue: 0.38)
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                // Track rings (dim backdrop)
                Circle()
                    .stroke(Color.violetDeep.opacity(0.14), lineWidth: lineWidth)
                    .frame(width: outerRadius * 2, height: outerRadius * 2)
                Circle()
                    .stroke(Color.cyanGlow.opacity(0.10), lineWidth: lineWidth)
                    .frame(width: innerRadius * 2, height: innerRadius * 2)

                // Outer arc – Violet (Confidence)
                GaugeArc(startAngle: 145, endAngle: 145 + 250 * Double(confidence) / 100)
                    .stroke(
                        AngularGradient(
                            colors: [.violetDeep, .violetMid, .violetDeep.opacity(0.55)],
                            center: .center,
                            startAngle: .degrees(145), endAngle: .degrees(395)
                        ),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )
                    .frame(width: outerRadius * 2, height: outerRadius * 2)
                    .scaleEffect(outerProgress)
                    .shadow(color: .violetMid.opacity(glowPulse ? 0.75 : 0.35), radius: glowPulse ? 16 : 8)

                // Inner arc – Cyan (AI Score)
                GaugeArc(startAngle: 145, endAngle: 145 + 250 * Double(aiScore) / 100)
                    .stroke(
                        AngularGradient(
                            colors: [.cyanMid, .cyanGlow, .cyanMid.opacity(0.5)],
                            center: .center,
                            startAngle: .degrees(145), endAngle: .degrees(395)
                        ),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )
                    .frame(width: innerRadius * 2, height: innerRadius * 2)
                    .scaleEffect(innerProgress)
                    .shadow(color: .cyanGlow.opacity(glowPulse ? 0.75 : 0.35), radius: glowPulse ? 14 : 6)

                // Centre gap text
                VStack(spacing: 2) {
                    Text("\(gapPoints > 0 ? "+" : "")\(gapPoints)")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [gapColor, gapColor.opacity(0.7)],
                                           startPoint: .top, endPoint: .bottom)
                        )
                        .shadow(color: gapColor.opacity(0.55), radius: 10)
                        .contentTransition(.numericText())
                    Text("pts gap")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.42))
                        .kerning(0.5)
                }
            }
            .frame(height: outerRadius * 2 + 10)
            .padding(.top, 4)

            // Confidence / AI Score labels
            HStack(spacing: 0) {
                HStack(spacing: 5) {
                    Circle().fill(Color.violetMid).frame(width: 7, height: 7)
                    Text("Confidence: \(confidence)%")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.violetMid)
                }
                .frame(maxWidth: .infinity)

                HStack(spacing: 5) {
                    Circle().fill(Color.cyanGlow).frame(width: 7, height: 7)
                    Text("AI Score: \(aiScore)%")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.cyanGlow)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.top, 16)
            .padding(.horizontal, 8)
        }
        .onAppear {
            withAnimation(.spring(response: 1.1, dampingFraction: 0.72).delay(0.15)) { outerProgress = 1 }
            withAnimation(.spring(response: 1.3, dampingFraction: 0.72).delay(0.30)) { innerProgress = 1 }
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true).delay(0.8)) { glowPulse = true }
        }
    }
}

// MARK: - Main View
struct StreamingAIRevealView: View {

    let streamingState: StreamingState
    let partial: AIAnalysisResult.PartiallyGenerated?
    let finalResult: AIAnalysisResult?
    let profile: EvaluationProfile?
    let predictedScore: Int
    let confidence: Int
    var showPredicted: Bool = true

    @State private var pulseGlow  = false
    @State private var cardAppear = false

    private var displayScore: Int {
        finalResult?.accuracyScore ?? partial?.accuracyScore ?? 0
    }

    private var gapValue: Int { displayScore - (showPredicted ? predictedScore : confidence) }

    private var zoneLabel: String {
        if gapValue < -25 { return "Overconfident Zone" }
        if gapValue >  25 { return "Underconfident Zone" }
        if gapValue < -10 { return "Slightly Overconfident" }
        if gapValue >  10 { return "Slightly Underestimating" }
        return "Well Calibrated ✓"
    }

    private var gapColor: Color {
        let gap = abs(gapValue)
        if gap <= 10 { return Color(red: 0.3, green: 0.85, blue: 0.5) }
        if gap <= 25 { return .amberWarm }
        return Color(red: 0.95, green: 0.38, blue: 0.38)
    }

    var body: some View {
        ZStack {
            atmosphericBackground

            VStack(alignment: .leading, spacing: 0) {
                headerRow
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 12)

                switch streamingState {
                case .idle:
                    EmptyView()

                case .preparing:
                    statusView(icon: "hourglass", label: "Initializing ClarityAI evaluation…", color: .violetMid)

                case .toolCalling:
                    toolCallingView.padding(.horizontal, 16)

                case .streaming:
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 12) {
                            gaugeHero
                            if let p = partial { streamingCards(partial: p) }
                        }
                        .padding(.bottom, 24)
                    }

                case .complete:
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 12) {
                            gaugeHero
                            if let result = finalResult {
                                finalCards(result: result)
                            }
                        }
                        .padding(.bottom, 24)
                    }

                case .failed(let message):
                    failureView(message: message).padding(.horizontal, 16)
                }
            }
        }
        .scaleEffect(cardAppear ? 1 : 0.96)
        .opacity(cardAppear ? 1 : 0)
        .onAppear {
            pulseGlow = true
            withAnimation(.spring(response: 0.55, dampingFraction: 0.8)) { cardAppear = true }
        }
    }

    // MARK: Atmospheric Background
    private var atmosphericBackground: some View {
        ZStack {
            Color.cosmicBg
            // Violet nebula – top-right
            Ellipse()
                .fill(RadialGradient(colors: [Color.violetDeep.opacity(0.50), .clear],
                                     center: .center, startRadius: 0, endRadius: 180))
                .frame(width: 280, height: 200)
                .offset(x: 90, y: -70)
                .blur(radius: 52)
            // Cyan nebula – bottom-left
            Ellipse()
                .fill(RadialGradient(colors: [Color.cyanGlow.opacity(0.22), .clear],
                                     center: .center, startRadius: 0, endRadius: 160))
                .frame(width: 240, height: 180)
                .offset(x: -80, y: 130)
                .blur(radius: 56)
            Color.white.opacity(0.025)
        }
    }

    // MARK: Header
    private var headerRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("AI Result Reveal")
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(.white)
                Text("Metacognition Analysis")
                    .font(.caption.weight(.medium))
                    .foregroundColor(.white.opacity(0.42))
                    .kerning(0.3)
            }
            Spacer()
            if streamingState == .streaming {
                HStack(spacing: 6) {
                    Circle().fill(Color.violetMid).frame(width: 7, height: 7)
                        .scaleEffect(pulseGlow ? 1.35 : 0.75)
                        .animation(.easeInOut(duration: 0.55).repeatForever(), value: pulseGlow)
                    Text("LIVE")
                        .font(.caption2.weight(.black))
                        .foregroundColor(.violetMid)
                        .kerning(1)
                }
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(Color.violetDeep.opacity(0.25))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.violetMid.opacity(0.4), lineWidth: 1))
            }
        }
    }

    // MARK: Gauge Hero
    @ViewBuilder
    private var gaugeHero: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(LinearGradient(
                    colors: [Color.violetDeep.opacity(0.28), Color.cyanGlow.opacity(0.07), Color.white.opacity(0.03)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(LinearGradient(
                    colors: [Color.violetMid.opacity(0.40), Color.cyanGlow.opacity(0.20)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ), lineWidth: 1)

            VStack(spacing: 0) {
                SpatialGaugeWidget(confidence: confidence, aiScore: displayScore, gapPoints: gapValue)
                    .padding(.vertical, 20)
                    .padding(.horizontal, 16)

                if streamingState == .complete {
                    Text(zoneLabel)
                        .font(.caption.weight(.bold))
                        .foregroundColor(gapColor)
                        .padding(.horizontal, 14).padding(.vertical, 6)
                        .background(gapColor.opacity(0.15))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(gapColor.opacity(0.35), lineWidth: 1))
                        .padding(.bottom, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .padding(.horizontal, 12)
    }

    // MARK: Insight Cards – Streaming
    private func streamingCards(partial: AIAnalysisResult.PartiallyGenerated) -> some View {
        VStack(spacing: 10) {
            if let concepts = partial.missingConcepts, !concepts.isEmpty {
                glassCard(icon: "exclamationmark.triangle.fill", title: "Missing Concepts", accent: .amberWarm) {
                    bulletList(items: concepts, color: .amberWarm)
                }
            } else {
                shimmerCard(title: "Missing Concepts", color: .amberWarm)
            }
            if let claims = partial.incorrectClaims, !claims.isEmpty {
                glassCard(icon: "xmark.circle.fill", title: "Incorrect Claims",
                          accent: Color(red: 0.95, green: 0.38, blue: 0.38)) {
                    bulletList(items: claims, color: Color(red: 0.95, green: 0.38, blue: 0.38))
                }
            }
            if let feedback = partial.constructiveFeedback, !feedback.isEmpty {
                glassCard(icon: "sparkles", title: "AI Feedback", accent: .violetMid) {
                    Text(feedback)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.white.opacity(0.88))
                        .lineSpacing(5)
                        .animation(.easeIn(duration: 0.2), value: feedback)
                }
            } else {
                shimmerCard(title: "AI Feedback", color: .violetMid)
            }
        }
        .padding(.horizontal, 12)
    }

    // MARK: Insight Cards – Final
    private func finalCards(result: AIAnalysisResult) -> some View {
        VStack(spacing: 10) {
            if !result.missingConcepts.isEmpty {
                glassCard(icon: "exclamationmark.triangle.fill", title: "Missing Concepts", accent: .amberWarm) {
                    bulletList(items: result.missingConcepts, color: .amberWarm)
                }
            }
            if !result.incorrectClaims.isEmpty {
                glassCard(icon: "xmark.circle.fill", title: "Incorrect Claims",
                          accent: Color(red: 0.95, green: 0.38, blue: 0.38)) {
                    bulletList(items: result.incorrectClaims, color: Color(red: 0.95, green: 0.38, blue: 0.38))
                }
            }
            glassCard(icon: "sparkles", title: "AI Feedback", accent: .violetMid) {
                Text(result.constructiveFeedback)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.88))
                    .lineSpacing(5)
            }
        }
        .padding(.horizontal, 12)
    }

    // MARK: Reusable Glass Card
    @ViewBuilder
    private func glassCard<Content: View>(
        icon: String, title: String, accent: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ZStack {
                    Circle().fill(accent.opacity(0.18)).frame(width: 32, height: 32)
                    Image(systemName: icon)
                        .font(.caption.weight(.bold))
                        .foregroundColor(accent)
                }
                .shadow(color: accent.opacity(0.40), radius: 6)
                Text(title)
                    .font(.subheadline.weight(.heavy))
                    .foregroundColor(.white)
            }
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(accent.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(accent.opacity(0.28), lineWidth: 1))
        .shadow(color: accent.opacity(0.12), radius: 8, x: 0, y: 2)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    // MARK: Bullet List
    private func bulletList(items: [String], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            ForEach(items, id: \.self) { item in
                HStack(alignment: .firstTextBaseline, spacing: 9) {
                    Circle().fill(color).frame(width: 5, height: 5).padding(.top, 3)
                    Text(item)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.white.opacity(0.88))
                }
                .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
    }

    // MARK: Shimmer Placeholder
    private func shimmerCard(title: String, color: Color) -> some View {
        HStack(spacing: 10) {
            Circle().fill(color.opacity(0.15)).frame(width: 32, height: 32)
            Text(title)
                .font(.subheadline.weight(.heavy))
                .foregroundColor(color.opacity(0.35))
            Spacer()
            ProgressView().scaleEffect(0.75).tint(color)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(color.opacity(0.15), lineWidth: 1))
    }

    // MARK: Status / Tool Calling / Failure
    private func statusView(icon: String, label: String, color: Color) -> some View {
        VStack(spacing: 18) {
            Image(systemName: icon).font(.system(size: 38)).foregroundColor(color)
                .shadow(color: color.opacity(0.5), radius: 12)
            Text(label).font(.subheadline.weight(.medium))
                .foregroundColor(.white.opacity(0.65))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    private var toolCallingView: some View {
        VStack(alignment: .leading, spacing: 14) {
            toolCallRow(icon: "doc.text.magnifyingglass", label: "Extracting concept rubric from model answer…", color: .violetMid)
            toolCallRow(icon: "waveform.path.ecg",        label: "Profiling your answer quality…", color: .cyanGlow)
            toolCallRow(icon: "brain",                    label: "Building evaluation context…", color: .amberWarm)
        }
        .padding(.vertical, 10)
    }

    private func toolCallRow(icon: String, label: String, color: Color) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(color.opacity(0.15)).frame(width: 36, height: 36)
                Image(systemName: icon).font(.subheadline.weight(.semibold)).foregroundColor(color)
            }
            .shadow(color: color.opacity(0.3), radius: 6)
            Text(label).font(.subheadline.weight(.medium)).foregroundColor(.white.opacity(0.85))
            Spacer()
            ProgressView().scaleEffect(0.8).tint(color)
        }
    }

    private func failureView(message: String) -> some View {
        VStack(spacing: 18) {
            Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 40)).foregroundColor(.amberWarm)
                .shadow(color: Color.amberWarm.opacity(0.5), radius: 14)
            Text("Analysis Incomplete").font(.headline.weight(.bold)).foregroundColor(.white)
            Text(message).font(.callout).foregroundColor(.white.opacity(0.6)).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }
}
