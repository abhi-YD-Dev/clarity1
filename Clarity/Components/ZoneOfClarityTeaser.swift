
import SwiftUI
import Charts


private struct TeaserPoint: Identifiable {
    let id = UUID()
    let confidence: Double
    let accuracy: Double

    private var gap: Int { Int(accuracy - confidence) }

    var zone: TestZone {
        if gap < -10 { return .overconfident }
        if gap > 10  { return .underconfident }
        return .zoneOfClarity
    }
}

private struct DiagonalPoint: Identifiable {
    let id = UUID()
    let x: Double
    let y: Double
}


struct ZoneOfClarityTeaser: View {

    private let samplePoints: [TeaserPoint] = [
        TeaserPoint(confidence: 30, accuracy: 55),
        TeaserPoint(confidence: 85, accuracy: 40),
        TeaserPoint(confidence: 60, accuracy: 65),
        TeaserPoint(confidence: 45, accuracy: 50),
        TeaserPoint(confidence: 70, accuracy: 90),
        TeaserPoint(confidence: 90, accuracy: 60)
    ]

    private let centerLine: [DiagonalPoint] = [
        DiagonalPoint(x: 0,  y: 0),
        DiagonalPoint(x: 100, y: 100)
    ]
    private let upperBand: [DiagonalPoint] = [
        DiagonalPoint(x: 0,  y: 10),
        DiagonalPoint(x: 90, y: 100)
    ]
    private let lowerBand: [DiagonalPoint] = [
        DiagonalPoint(x: 10, y: 0),
        DiagonalPoint(x: 100, y: 90)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            header

            chart
                .frame(height: 190)
                .padding(.top, 4)

            legendRow
        }
        .padding(20)
        .background(Color(red: 0.08, green: 0.08, blue: 0.13))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.green.opacity(0.18), Color.white.opacity(0.04)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .padding(.horizontal)
    }


    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 7) {
                    Image(systemName: "scope")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.green)
                    Text("YOUR ZONE OF CLARITY")
                        .font(.caption.weight(.black).width(.expanded))
                        .foregroundColor(.white.opacity(0.9))
                        .kerning(1.0)
                }
                Text("Once you start testing, your real confidence vs. accuracy will show up here.")
                    .font(.footnote.weight(.medium))
                    .foregroundColor(.white.opacity(0.5))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Text("SAMPLE")
                .font(.system(size: 9, weight: .black))
                .foregroundColor(.white.opacity(0.4))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.white.opacity(0.06))
                .clipShape(Capsule())
        }
    }

    private var chart: some View {
        Chart {
            ForEach(upperBand) { point in
                LineMark(x: .value("Confidence", point.x), y: .value("Accuracy", point.y),
                          series: .value("Series", "Upper"))
                    .foregroundStyle(Color.green.opacity(0.35))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))
            }
            ForEach(lowerBand) { point in
                LineMark(x: .value("Confidence", point.x), y: .value("Accuracy", point.y),
                          series: .value("Series", "Lower"))
                    .foregroundStyle(Color.green.opacity(0.35))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))
            }
            ForEach(centerLine) { point in
                LineMark(x: .value("Confidence", point.x), y: .value("Accuracy", point.y),
                          series: .value("Series", "Center"))
                    .foregroundStyle(Color.white.opacity(0.18))
                    .lineStyle(StrokeStyle(lineWidth: 1))
            }
            ForEach(samplePoints) { point in
                PointMark(
                    x: .value("Confidence", point.confidence),
                    y: .value("Accuracy", point.accuracy)
                )
                .foregroundStyle(point.zone.color.opacity(0.8))
                .symbolSize(70)
            }
        }
        .chartXScale(domain: 0...100)
        .chartYScale(domain: 0...100)
        .chartXAxis {
                    AxisMarks(position: .bottom, values: [0, 50, 100]) {
                        AxisValueLabel().foregroundStyle(Color.white.opacity(0.3))
                        AxisGridLine().foregroundStyle(Color.white.opacity(0.06))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading, values: [0, 50, 100]) {
                        AxisValueLabel().foregroundStyle(Color.white.opacity(0.3))
                        AxisGridLine().foregroundStyle(Color.white.opacity(0.06))
                    }
                }
        .chartPlotStyle { plot in
            plot.padding(.trailing, 8).padding(.bottom, 4)
        }
        .chartXAxisLabel("Confidence", alignment: .center)
        .chartYAxisLabel("Accuracy", alignment: .center)
    }

    private var legendRow: some View {
        HStack(spacing: 14) {
            legendItem(color: TestZone.underconfident.color, label: "Underconfident")
            legendItem(color: TestZone.zoneOfClarity.color,  label: "Zone of Clarity")
            legendItem(color: TestZone.overconfident.color,  label: "Overconfident")
        }
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(label)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(.white.opacity(0.45))
        }
    }
}


#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        ZoneOfClarityTeaser()
    }
}
