import SwiftUI
import SwiftData

struct FirstTimeHomeContent: View {
    let allTopics: [Topic]
    @Query private var allConcepts: [Concept]
    
    @State private var showingQuickCreate = false
    @State private var showingImportFlow  = false
    @State private var showingNoTopicsAlert = false
    
    // Using AppStorage for user name
    @AppStorage("userName") private var userName = ""
    
    // For navigating to a random Quick Demo topic
    @State private var selectedDemoTopic: Topic?
    
    private var optionalTopics: [Topic] { allTopics.filter { conceptFor($0)?.isCustom == false } }
    private var demoTopics:     [Topic] { Array(optionalTopics.prefix(3)) }
    private var recentlyAddedTopics: [Topic] { Array(allTopics.filter { conceptFor($0)?.isCustom == true }.reversed().prefix(5)) }

    var body: some View {
        VStack(spacing: 24) {
            
            // Bento Grid Top
            HStack(spacing: 16) {
                
                // Left Large Square (Calibration Engine)
                Button {
                    HapticManager.shared.impact(style: .light)
                    showingImportFlow = true
                } label: {
                    VStack(spacing: 16) {
                        RadarView()
                            .frame(height: 140)
                        
                        VStack(spacing: 4) {
                            Text("Awaiting your first test...")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white.opacity(0.5))
                            
                            Text("Calibration Engine")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white.opacity(0.3))
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(20)
                    .background(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .fill(Color(white: 0.12, opacity: 0.6))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                        )
                    }
                    .buttonStyle(.plain)
                    
                    // Right Column
                    VStack(spacing: 16) {
                        
                        // Top Right: Quick Demo
                        Button {
                            HapticManager.shared.impact(style: .medium)
                            let candidateTopics = !optionalTopics.isEmpty 
                                ? optionalTopics 
                                : allTopics.filter { conceptFor($0)?.isCustom == true }
                                
                            if let selected = candidateTopics.randomElement() {
                                selectedDemoTopic = selected
                            } else {
                                showingNoTopicsAlert = true
                            }
                        } label: {
                            VStack(alignment: .trailing, spacing: 12) {
                                HStack(alignment: .top) {
                                    Image("ob_brain")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 50, height: 50)
                                        .blendMode(.screen)
                                        .opacity(0.8)
                                        .offset(x: -10, y: -10)
                                    
                                    Spacer()
                                    
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("Quick")
                                            .font(.system(size: 13, weight: .bold))
                                        Text("Demo")
                                            .font(.system(size: 13, weight: .bold))
                                    }
                                    .foregroundColor(.white)
                                }
                                
                                Spacer()
                                
                                HStack(spacing: 4) {
                                    Text("Start")
                                        .font(.system(size: 13, weight: .bold))
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 11, weight: .bold))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Color(red: 0.35, green: 0.40, blue: 0.82))
                                .clipShape(Capsule())
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(Color(white: 0.12, opacity: 0.6))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                            )
                        }
                        .buttonStyle(.plain)
                        
                        // Bottom Right: Daily Streak
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Image(systemName: "flame")
                                    .font(.system(size: 24, weight: .regular))
                                    .foregroundColor(.white.opacity(0.4))
                                
                                Spacer()
                                
                                Text("Daily Streak")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            HStack {
                                Spacer()
                                VStack(alignment: .trailing, spacing: -4) {
                                    Text("0")
                                        .font(.system(size: 38, weight: .bold))
                                        .foregroundColor(.white)
                                    
                                    Text("0 Current Streak")
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundColor(.white.opacity(0.4))
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Color(white: 0.12, opacity: 0.6))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                        )
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal)
                .frame(height: 320)
                
                // Creator Studio Widget (Split-Pane)
                HStack(spacing: 0) {
                    // Left Half: Manual Entry
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Build Your\nKnowledge")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                            .lineSpacing(2)
                        
                        Button {
                            HapticManager.shared.impact(style: .medium)
                            showingQuickCreate = true
                        } label: {
                            HStack(spacing: 8) {
                                Text("Create Concept & Topic")
                                    .font(.system(size: 13, weight: .semibold))
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .bold))
                            }
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color(white: 0.15, opacity: 0.8))
                            .clipShape(Capsule())
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
                    
                    // Right Half: AI Import Radial Arc
                    ZStack(alignment: .bottomTrailing) {
                        // The glowing glass arc
                        CrescentArc()
                            .fill(Color(white: 0.12, opacity: 0.6))
                            .overlay(
                                CrescentArc()
                                    .stroke(Color.cyan.opacity(0.4), lineWidth: 1)
                            )
                            .shadow(color: Color.cyan.opacity(0.2), radius: 10, x: -5, y: -5)
                            .frame(width: 100, height: 100)
                            .offset(x: -46, y: -46)
                        
                        // Icons along the arc
                        // Text (Left)
                        VStack(spacing: 6) {
                            Image(systemName: "text.alignleft")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Text").font(.system(size: 9))
                        }
                        .foregroundColor(.white)
                        .offset(x: -113, y: -28)
                        
                        // Voice (Center-Left)
                        VStack(spacing: 2) {
                            Image(systemName: "mic.fill")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Voice").font(.system(size: 9))
                        }
                        .foregroundColor(.white)
                        .offset(x: -87, y: -87)
                        
                        // Scan (Top)
                        VStack(spacing: 1) {
                            Image(systemName: "doc.text.viewfinder")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Scan").font(.system(size: 9))
                        }
                        .foregroundColor(.white)
                        .offset(x: -32, y: -107)
                        
                        // The glowing + button
                        Button {
                            HapticManager.shared.impact(style: .medium)
                            showingImportFlow = true
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(Color(red: 0.35, green: 0.40, blue: 0.82))
                                    .frame(width: 44, height: 44)
                                
                                Image(systemName: "plus")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .shadow(color: Color(red: 0.35, green: 0.40, blue: 0.82).opacity(0.5), radius: 15, x: 0, y: 0)
                        }
                        .offset(x: -24, y: -24)
                    }
                    .frame(width: 140, height: 140, alignment: .bottomTrailing)
                }
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color(white: 0.12, opacity: 0.6))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
                )
                .padding(.horizontal)

                if !recentlyAddedTopics.isEmpty {
                    RecentlyAddedCarousel(topics: recentlyAddedTopics) { topic in
                        selectedDemoTopic = topic
                    }
                }
                
                Spacer()
            }
        // Navigation for Quick Demo
        .navigationDestination(item: $selectedDemoTopic) { topic in
            TestWizardView(topic: topic)
        }
        .sheet(isPresented: $showingQuickCreate) { QuickCreateFlowView() }
        .sheet(isPresented: $showingImportFlow) { ImportConceptView() }
        .alert("No Topics Available", isPresented: $showingNoTopicsAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Please create a concept and topic first to start calibration.")
        }
    }

    private func conceptFor(_ topic: Topic) -> Concept? {
        allConcepts.first { $0.topics.contains(where: { $0.id == topic.id }) }
    }
}

struct RecentlyAddedCarousel: View {
    let topics: [Topic]
    let onSelect: (Topic) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text("Recently Added")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
                HStack(spacing: 3) {
                    Text("View All")
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .bold))
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.4))
            }
            .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(Array(topics.enumerated()), id: \.element.id) { index, topic in
                        RecentlyAddedCard(topic: topic, index: index, onSelect: onSelect)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

struct RecentlyAddedCard: View {
    let topic: Topic
    let index: Int
    let onSelect: (Topic) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Difficulty Badge
            HStack(spacing: 6) {
                Circle()
                    .fill(topic.difficulty.color)
                    .frame(width: 8, height: 8)
                    .shadow(color: topic.difficulty.color.opacity(0.8), radius: 6, x: 0, y: 0)
                
                Text(topic.difficulty.rawValue.capitalized)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            VStack(alignment: .leading, spacing: 4) {
                Text(topic.title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                Text(topic.question)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.5))
                    .lineLimit(1)
            }
            .padding(.bottom, 8)
        }
        .padding(20)
        .frame(width: 240, height: 160, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(white: 0.12, opacity: 0.6))
                
                // Light leak
                Ellipse()
                    .fill(index % 2 == 0 ? Color.cyan : Color.purple)
                    .blur(radius: 40)
                    .frame(width: 120, height: 120)
                    .offset(x: 80, y: -60)
            }
        )
        .overlay(
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
                
                // Floating Action Button
                Button {
                    HapticManager.shared.impact(style: .medium)
                    onSelect(topic)
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.35, green: 0.40, blue: 0.82))
                            .frame(width: 32, height: 32)
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .shadow(color: Color(red: 0.35, green: 0.40, blue: 0.82).opacity(0.5), radius: 8, x: 0, y: 4)
                }
                .buttonStyle(.plain)
                .padding(16)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct RadarView: View {
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            ForEach(0..<4) { index in
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [Color.accentCyan.opacity(0.5), Color.purple.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                    .frame(width: CGFloat(40 + index * 40))
                    .scaleEffect(isAnimating ? 1.2 : 0.8)
                    .opacity(isAnimating ? 0.0 : 1.0 - Double(index) * 0.2)
                    .animation(
                        .linear(duration: 2.5)
                        .repeatForever(autoreverses: false)
                        .delay(Double(index) * 0.4),
                        value: isAnimating
                    )
            }
            
            // Core
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.accentCyan.opacity(0.6), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 20
                    )
                )
                .frame(width: 40, height: 40)
                .scaleEffect(isAnimating ? 1.1 : 0.9)
                .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isAnimating)
        }
        .onAppear {
            isAnimating = true
        }
    }
}

struct CrescentArc: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.maxX, y: rect.maxY)
        let outerRadius = rect.width
        let innerRadius = rect.width - 50
        let midRadius = rect.width - 25
        let capRadius: CGFloat = 25
        
        // 1. Outer arc from 180 to 270
        path.addArc(center: center, radius: outerRadius, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        
        // 2. Cap at 270 (top)
        let topCapCenter = CGPoint(x: center.x, y: center.y - midRadius)
        path.addArc(center: topCapCenter, radius: capRadius, startAngle: .degrees(270), endAngle: .degrees(90), clockwise: false)
        
        // 3. Inner arc from 270 to 180
        path.addArc(center: center, radius: innerRadius, startAngle: .degrees(270), endAngle: .degrees(180), clockwise: true)
        
        // 4. Cap at 180 (left)
        let leftCapCenter = CGPoint(x: center.x - midRadius, y: center.y)
        path.addArc(center: leftCapCenter, radius: capRadius, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
        
        path.closeSubpath()
        return path
    }
}
